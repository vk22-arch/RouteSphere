from datetime import datetime, timezone
from math import radians, sin, cos, sqrt, atan2
from typing import Optional
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
app=FastAPI(title="RouteSphere Tracking & Route Service",version="1.0.0")
events={}
class GPSEvent(BaseModel):
    event_key:str=Field(min_length=8)
    shipment_id:str
    latitude:float=Field(ge=-90,le=90)
    longitude:float=Field(ge=-180,le=180)
    speed_kph:float=Field(default=0,ge=0,le=250)
    recorded_at:datetime
class Stop(BaseModel):
    id:str
    latitude:float=Field(ge=-90,le=90)
    longitude:float=Field(ge=-180,le=180)
    demand_kg:float=Field(default=0,ge=0)
    window_start:Optional[datetime]=None
    window_end:Optional[datetime]=None
class OptimizeRequest(BaseModel):
    start_latitude:float=Field(ge=-90,le=90)
    start_longitude:float=Field(ge=-180,le=180)
    capacity_kg:float=Field(gt=0)
    stops:list[Stop]
def km(a,b):
    r=6371
    dlat=radians(b[0]-a[0]);dlon=radians(b[1]-a[1])
    x=sin(dlat/2)**2+cos(radians(a[0]))*cos(radians(b[0]))*sin(dlon/2)**2
    return 2*r*atan2(sqrt(x),sqrt(1-x))
@app.get("/health")
def health(): return {"status":"ok","service":"tracking-route"}
@app.post("/events")
def ingest(e:GPSEvent):
    bucket=events.setdefault(e.shipment_id,{})
    if e.event_key in bucket:return {"accepted":False,"duplicate":True}
    bucket[e.event_key]=e
    return {"accepted":True,"duplicate":False}
@app.get("/shipments/{shipment_id}/latest")
def latest(shipment_id:str):
    bucket=events.get(shipment_id,{})
    if not bucket:return {"latest":None}
    e=max(bucket.values(),key=lambda x:x.recorded_at)
    return {"latest":e.model_dump(mode="json")}
@app.get("/shipments/{shipment_id}/eta")
def eta(shipment_id:str):
    item=latest(shipment_id)["latest"]
    if not item:raise HTTPException(404,"No GPS events for shipment")
    speed=max(float(item["speed_kph"]),20)
    return {"shipment_id":shipment_id,"estimated_speed_kph":speed,"method":"distance requires destination coordinates; baseline ETA is indicative only"}
@app.post("/routes/optimize")
def optimize(req:OptimizeRequest):
    total=sum(s.demand_kg for s in req.stops)
    if total>req.capacity_kg:raise HTTPException(422,"Vehicle capacity exceeded")
    remaining=req.stops.copy();pos=(req.start_latitude,req.start_longitude);ordered=[];distance=0
    while remaining:
        nxt=min(remaining,key=lambda s:km(pos,(s.latitude,s.longitude)))
        leg=km(pos,(nxt.latitude,nxt.longitude));distance+=leg
        ordered.append({"id":nxt.id,"leg_distance_km":round(leg,2)})
        pos=(nxt.latitude,nxt.longitude);remaining.remove(nxt)
    return {"ordered_stops":ordered,"estimated_distance_km":round(distance,2),"total_demand_kg":total,"algorithm":"nearest-neighbour haversine heuristic","limitations":["straight-line distance, not road distance","does not solve time windows optimally","heuristic may be suboptimal"]}
@app.get("/analytics/fleet")
def fleet():
    all_events=[e for b in events.values() for e in b.values()]
    return {"shipments_with_events":len(events),"gps_events":len(all_events)}
