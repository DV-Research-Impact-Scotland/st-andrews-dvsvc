// set up map and marker group
var map = L.map('map').setView([51.505, -0.09], 13);
var currentMarkerGroup = L.featureGroup()
currentMarkerGroup.addTo(map)
var charitiesToShow = []

//const form = document.querySelector("#locinfo");

//Receive form data, retrieve all charities within radius and siaplay as circle markers, convert postcode to coordinates and display as marker, and a circle indicating radius
async function sendLocation() {
  const formData = new FormData();
  formData.append("loc", loc)
  formData.append("dist", dist)
  //console.log(formData.get("loc"))
  
  try {
    const response = fetch(`${SCRIPT_ROOT}/mapApi/loc`, {
      method: "POST",
      body: formData,
    }).then(resp => resp.json()).then(d => {console.log(d);
      if (d.charities.length == 0){
        window.alert("Not accepted location, redicrecting to main map view")
        window.location.replace(`${SCRIPT_ROOT}/map/`)
      }
      document.getElementById("extra").innerHTML += `Showing actual search radius of ${d.actual_dist}km`

      // adding services in radius to map
       charitiesToShow = d.charities; 
       addCharitiesToMap(d.charities); 
       // convert postcode to lat-long coordinates
       fetch(`${SCRIPT_ROOT}/convert/${loc}`).then(resp => resp.json()).then(p => {
        // add pointer marker of searched location
        currentMarkerGroup.addLayer(L.marker([p[1], p[2]]));
        // add boundary of search radius
        const boundary = new L.Circle([p[1], p[2]], {radius: d.actual_dist*1000, color:"#0000FF", fillOpacity:0.01 });
        currentMarkerGroup.addLayer(boundary)
        boundary.bringToBack()
        // Recenter map on search radius
        map.flyToBounds(currentMarkerGroup.getBounds())  
    }); 
  })} catch (e) {
    console.error(e);
  }
}

// Add listener to form submit button
//form.addEventListener("submit", (event) => {
//  event.preventDefault();
//  sendLocation();
//});

// Adds a charity marker to map for each service in list. Uses same card as list view
function addCharitiesToMap(data){
    // remove previous markers and regenerate
    currentMarkerGroup.clearLayers()
    let charityMarkers = L.markerClusterGroup();
    for (let d of data) {
        //console.log(d)
        if (d.latitude && d.longitude) {
            // add circle marker for service - may be nice to change to zone marker is possible
            bounds = [[d.bounds[0], d.bounds[2]], [d.bounds[1], d.bounds[3]]]
            let m = new L.Rectangle(bounds, {color:"#c800ff", fillColor:"#c800ff", fillOpacity:0.1})
            charityMarkers.addLayer(m)
            // add card pop up with description. Only include distance is searched
            let dist = "distance" in d ? `<br> ${(d.distance/1000).toFixed(2)}km away`: ''
            m.bindPopup(`<div onclick="location.href='${SCRIPT_ROOT}/charity/${d.charity_id}';" class='popup'">
                <h3>${d.charity_name}</h3>
                <a href='${d.url}' class="popup-link"> ${d.url} </a>
                <br>
                <br>
                ${d.location_name} ${dist}
                <br>
                <br>
                ${d.summary}
                <br>

                </div>`)

        }
    } 

    // ensure all added to map
    currentMarkerGroup.addLayer(charityMarkers)
    map.addLayer(currentMarkerGroup)  
}

// make rectangles clusterable
// Source - https://stackoverflow.com/a/45813585
// Posted by ghybs
// Retrieved 2026-12-01, License - CC BY-SA 3.0

// Compute a polygon "center", use your favourite algorithm (centroid, etc.)
L.Polygon.addInitHook(function() {
  this._latlng = this._bounds.getCenter();
});

// Provide getLatLng and setLatLng methods for
// Leaflet.markercluster to be able to cluster polygons.
L.Polygon.include({
  getLatLng: function() {
    return this._latlng;
  },
  setLatLng: function() {} // Dummy method.
});

// end copied section

// add map
L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    maxZoom: 19,
    attribution: '&copy; <a href="http://www.openstreetmap.org/copyright">OpenStreetMap</a>'
}).addTo(map);

// add all charities onto map originally
//const formData = new FormData(form);

if (loc == "Postcode" || dist == "Distance"){
  fetch(allCharitiesURL).then(resp => resp.json()).then(d => {charitiesToShow = d; addCharitiesToMap(d)}) 
} else {
  sendLocation()
}

// add legend
let legendIsOpen = false;

function openLegend(){
  if (legendIsOpen){
    legendIsOpen = false;
    document.getElementById("legend_button").innerHTML="Show Legend"
    document.getElementById("legend_text").style.display = "none";
  } else {
    legendIsOpen = true;
    document.getElementById("legend_button").innerHTML="Hide Legend"
    document.getElementById("legend_text").style.display = "flex";
  }
}

var legend = L.control();
legend.onAdd = function(map){
  const lDiv = L.DomUtil.create('div');
  lDiv.innerHTML = "<button onclick='openLegend()' id='legend_button'>Show Legend</button> <div id='legend_text' class='legend_text', style='display:none'> Purple boxes: charity service areas <br> Circles with numbers: groupings of charity services, zoom in and they will separate <br> Blue pin: location you searched, <br> Blue circle : search radius </div>"
  return lDiv;
};



legend.addTo(map);
