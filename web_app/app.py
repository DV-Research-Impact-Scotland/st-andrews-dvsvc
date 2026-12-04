from flask import Flask, request, render_template, redirect, url_for, session, flash
import queries
from geopy.geocoders import Nominatim
from geopy.extra.rate_limiter import RateLimiter
import geopy.distance
UK_LENGTH = 1000
USER_AGENT = "DASAD/0.1"
DELAY = 1
PAGE_LIMIT = 10
app = Flask(__name__)
geolocator = Nominatim(user_agent=USER_AGENT)
geocode = RateLimiter(geolocator.geocode, min_delay_seconds=DELAY)


"""
Retrieves coordinates of a given string location/postcode
"""
@app.route("/convert/<location>", methods = ["GET"])
def get_coordinates(location: str):
    try:
      conv = geocode(f"{location}, UK", exactly_one=True)
      if conv is not None:
         return [conv.address, conv.latitude, conv.longitude]
      return [None, None, None, None]
    except Exception as e:
      print(f"Error: {e}")
      return [None, None, None, None]

"""
Takes in postcode and distance from form, and obtains list of charities in that distance, or nearest reasonable distance
"""
@app.route("/", methods = ['POST', 'GET'])
@app.route("/<loc>/<dist>")
def location_filter(loc="Postcode", dist="Distance"):
    print(loc)
    print(dist)
    if request.method != "POST" and (loc == "Postcode" or dist=="Distance"):
        return redirect(url_for("all_charity_list", page=1))
    if request.method == "POST":
        current_loc = request.form["loc"]
        current_dist = int(request.form["dist"])
    elif loc != "Postcode" and dist != "Distance":
        current_loc = loc
        current_dist = int(dist)
    original_dist = current_dist
    address, lat, long = get_coordinates(current_loc)
    if address is None:
        nearby = []
    else:
        nearby = queries.get_locations(lat, long, int(current_dist))
        # expand until either item found or length of UK covered 
        while nearby == [] and current_dist < UK_LENGTH:
            current_dist = current_dist + 50
            nearby = queries.get_locations(lat, long, int(current_dist))
    
    # distance should be 1000 or not a location, so just search for all UK charities. Paginate search
    if nearby == []:
        return redirect(url_for("all_charity_list", page=1, err="True"))
    else:
        return redirect(url_for("search_charity_list",location = current_loc, distance=original_dist, current_dist = current_dist, page=1))



""" Paginates all uk search. Access separately, or through search"""
@app.route("/all/<page>")
@app.route("/all/<page>/<err>")
def all_charity_list(page, location="Postcode", distance="Distance", current_dist=0, err="False"): #current_dist to match search_charity_list
    # Have to requery database for each page - see if can avoid this, consider using cookies or session?
    charity_list = queries.get_all_charities()
    page = int(page)
    # list all charities within given range for that page, calculated from current length and the page limit (number of charities per page)
    print(int(len(charity_list)/PAGE_LIMIT))
    return render_template("index.html", charities=charity_list[(page-1)*PAGE_LIMIT: (page)*PAGE_LIMIT], num_pages=int(len(charity_list)/PAGE_LIMIT), curr_page=page, loc=location, dist=distance, func="all_charity_list", err=err)

""" Paginates search result for location and distance"""
@app.route("/<location>/<distance>/<current_dist>/<page>")
def search_charity_list(page, location, distance, current_dist):
    address, lat, long  = get_coordinates(location)
    # As in all_charity_list, have to requery database each time - limit to only values needed?
    if address is None:
        charity_list = []
    else:
        charity_list = queries.get_locations(lat, long, int(current_dist))

    if charity_list == []:
        return redirect(url_for("all_charity_list", page=1, err="True"))

    page = int(page)
    # list all charities within given range for that page, calculated from current length and the page limit (number of charities per page)
    return render_template("index.html", charities=charity_list[(page-1)*PAGE_LIMIT: (page)*PAGE_LIMIT], num_pages=int(len(charity_list)/PAGE_LIMIT), curr_page=page, loc=location, dist=distance, current_dist= current_dist, func="search_charity_list", err="False")


"""
Information about charity with that index number displayed in own page
"""
@app.route("/charity/<index>")
def charity_page(index):
    # get and display information about charity in general.
    charity_info = queries.get_charity_info_by_id(index)
    if charity_info == []:
        return render_template("charity.html", charity_name="Unknown Charity", url="", summary="", charity_num="", service_list=[] )
    charity_info = charity_info[0]
    
    # Get and display information about each service charity provides
    service_info = queries.get_all_service_info_by_charity_id(index)

    return render_template("charity.html", charity_name=charity_info[3], url=charity_info[0], summary=charity_info[1], charity_num=charity_info[2], service_list=service_info)

""" Show map view """

@app.route("/map/<location>/<distance>", methods = ['POST', 'GET'])
def map_view(location="Postcode", distance="Distance"):
    print(request.method)
    if request.method == "POST":
        location = request.form["loc"]
        distance = int(request.form["dist"])
        return redirect(url_for("map_view", location=location, distance=distance))

    return render_template("map.html", loc=location, dist=distance)

@app.route("/map/", methods = ['POST', 'GET'])
def all_map():
    if request.method == "POST":
        location = request.form["loc"]
        distance = int(request.form["dist"])
        return redirect(url_for("map_view", location=location, distance=distance))
    return render_template("map.html", loc="Postcode", dist="Distance")


"""Returns list of all charitys for map view"""
@app.route("/mapApi/all",  methods = ['GET'])
def get_all_charity_info():
    return list(map(lambda x: {"charity_id": x[0], "charity_name": x[1], "location_name": x[2], "latitude": x[3], "longitude": x[4], "url": x[5], "summary": x[6], "bounds":[x[7], x[8], x[9], x[10]]},  queries.get_all_locations()))

"""Returns list of charities within search radius from form"""
@app.route("/mapApi/loc", methods = ['POST', 'GET'])
def get_filtered_locations():
    if request.method == "POST":
        current_loc = request.form["loc"]
        current_dist = int(request.form["dist"])
        original_dist = current_dist
        address, lat, long = get_coordinates(current_loc)
        if address is None:
            nearby = []
        else:
            nearby = queries.get_locations(lat, long, int(current_dist))
            # expand until either item found or length of UK covered 
            while nearby == [] and current_dist < UK_LENGTH:
                current_dist = current_dist + 50
                nearby = queries.get_locations(lat, long, int(current_dist))
    
        return {"actual_dist": current_dist, "charities": list(map(lambda x: {"charity_id": x[0], "charity_name": x[1], "location_name": x[2],  "url": x[3], "summary": x[4], "distance": x[5], "latitude": x[6], "longitude": x[7], "bounds":[x[8], x[9], x[10], x[11]]},  nearby))}
