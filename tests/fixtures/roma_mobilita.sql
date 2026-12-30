BEGIN TRANSACTION;
CREATE TABLE departures(
  stop_id TEXT NOT NULL,
  pattern_id INTEGER NOT NULL REFERENCES patterns(id),
  service INTEGER NOT NULL REFERENCES services(id),
  minutes TEXT NOT NULL,
  PRIMARY KEY(stop_id, pattern_id, service)
) WITHOUT ROWID;
INSERT INTO "departures" VALUES('s1',1,1,'480');
INSERT INTO "departures" VALUES('s1',2,1,'1441');
INSERT INTO "departures" VALUES('s1',3,1,'750');
CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT NOT NULL);
INSERT INTO "meta" VALUES('schema','1');
CREATE TABLE patterns(
  id INTEGER PRIMARY KEY,
  route_id TEXT NOT NULL,
  direction_id TEXT NOT NULL,
  headsign TEXT NOT NULL
);
INSERT INTO "patterns" VALUES(1,'bus','0','West');
INSERT INTO "patterns" VALUES(2,'metro','1','West');
INSERT INTO "patterns" VALUES(3,'tram','0','West');
CREATE TABLE services(id INTEGER PRIMARY KEY, service_id TEXT NOT NULL UNIQUE);
INSERT INTO "services" VALUES(1,'svc');
CREATE TABLE trips(trip_id TEXT PRIMARY KEY, pattern_id INTEGER NOT NULL REFERENCES patterns(id)) WITHOUT ROWID;
INSERT INTO "trips" VALUES('tb',1);
INSERT INTO "trips" VALUES('tm',2);
INSERT INTO "trips" VALUES('tt',3);
COMMIT;
