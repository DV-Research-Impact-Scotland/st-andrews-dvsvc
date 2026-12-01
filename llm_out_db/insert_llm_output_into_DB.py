import psycopg2
import pandas as pd
import phonenumbers
import ast
from geopy.geocoders import Nominatim
from geopy.extra.rate_limiter import RateLimiter
from llm_setup import get_db_logger, connect, accessors
FILE = "extracted_data.csv"
USER_AGENT = "DASAD/0.1"
DELAY = 1

# returns phone number in standardised E164 format
def standardise_phone_number(x):
   try:
      return phonenumbers.format_number(phonenumbers.parse(str(x), "GB"), phonenumbers.PhoneNumberFormat.E164)
   except:
      return "nan"

# merges corrections to replace incorrect llm values
def merge(file: str):
    df = pd.read_csv(file, usecols=["url", "charity_numbers", "summary", "charity_name", "services", "charity_numbers_corrected","summary_corrected","services_corrected", "charity_name_corrected", "url_corrected"] )
    df["url_corrected"] = df["url_corrected"].fillna(df["url"])
    df["charity_numbers_corrected"] = df["charity_numbers_corrected"].fillna(df["charity_numbers"])
    df["summary_corrected"] = df["summary_corrected"].fillna(df["summary"])
    df["services_corrected"] = df["services_corrected"].fillna(df["services"])
    df["charity_name_corrected"] = df["charity_name_corrected"].fillna(df["charity_name"])
    df = df[["charity_numbers_corrected","summary_corrected","services_corrected", "charity_name_corrected", "url_corrected"]]

    return df

def convertLocation(loc: str):
   try:
      conv = geocode(f"{loc}, UK", exactly_one=True)
      if conv is not None:
         return conv.latitude, conv.longitude, conv.raw["boundingbox"][0], conv.raw["boundingbox"][1], conv.raw["boundingbox"][2], conv.raw["boundingbox"][3]
      return None, None
   except Exception as e:
      print(f"Error: {e}")
      return None, None

if __name__ == "__main__":
    LOGGER = get_db_logger()
    conn = connect.connect()
    geolocator = Nominatim(user_agent=USER_AGENT)
    geocode = RateLimiter(geolocator.geocode, min_delay_seconds=DELAY)
  
    # need to clean up csv file - have to merge corrected with original, so all values are correct. corrected columns only contain corrections where necessary
    df = merge(FILE)
    all_locs = []
   
    for row in df.itertuples():
      try:
         # insert charity
         with conn:
            charity_id = accessors.insert_charity(conn, str(row.url_corrected).strip(), str(row.charity_name_corrected).strip(), str(row.summary_corrected).strip())
            
         
         # insert charity nums
         charity_nums = ast.literal_eval(row.charity_numbers_corrected)
         for c in charity_nums:
            if charity_nums[c] is not None and charity_nums[c] != "":
               try:
                  with conn:
                     accessors.insert_charity_number(conn, charity_id, charity_nums[c].strip(), c.strip())
               except Exception as e:
                  print(f"Error: {e}")

         # insert service
         try:
            services = ast.literal_eval(row.services_corrected)
         except Exception as e:
            print(f"Error: {e}")
            print(f"Incorrect  formatting of row: " + str(row))
            services = []

         for s in services:
            try:
               with conn:
                  service_id = accessors.insert_service(conn, charity_id, s["description"])
               # insert phone numbers for service
               if 'phone' in s and s['phone']:
                  phone = s['phone'].split(",")
                  for p in phone:
                     try: 
                        with conn:
                           accessors.insert_phone_num(conn,  service_id, standardise_phone_number(p))
                     except Exception as e:
                        print(f"Error: {e}")

               # insert emails for service
               if 'email' in s and s['email']:
                  email = s['email'].split(",")
                  for e in email:
                     try: 
                        with conn:
                           accessors.insert_email(conn, service_id, e.strip())
                     except Exception as e:
                        print(f"Error: {e}")

               # add locations of service, add to location table if not seen already
               if 'locations' in s and s['locations']:
                  try:
                     for l in s['locations']:
                        if l not in all_locs:
                           all_locs.append(l)
                           #converts string to latitude/longitude coordinations, with rate limiting
                           lat, long, lat_min, lat_max, long_min, long_max = convertLocation(l)

                           with conn:
                              if lat is not None and long is not None:
                                 accessors.insert_location(conn, len(all_locs) - 1,  str(l).strip(), lat, long, lat_min, lat_max, long_min, long_max)
                              else:
                                 accessors.insert_location_no_coords(conn, len(all_locs) -1, str(l).strip())

                        with conn:
                           accessors.insert_service_location(conn, service_id, all_locs.index(l))

                  except Exception as e:
                     print(f"Error: {e}")

            except Exception as e:
                  print(f"Error: {e}")

      except Exception as e:
         print(f"Error: {e}")


      

    conn.close()