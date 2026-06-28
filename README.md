# sml-coords

A zero-dependency Standard ML library for astronomical coordinate transformations and related utilities. Converts between equatorial, horizontal, ecliptic, and galactic coordinate systems; implements IAU 1976 precession; computes Greenwich and Local Sidereal Time; and provides atmospheric refraction corrections.

## API

| Function | Description |
|---|---|
| `obliquityJ2000 : real` | Obliquity of the ecliptic at J2000 (23.4392911°) |
| `deg2rad : real -> real` | Degrees to radians |
| `rad2deg : real -> real` | Radians to degrees |
| `norm360 : real -> real` | Normalize angle to [0, 360) |
| `eqToHorizon {lat,lst,ra,dec}` | Equatorial → horizontal (alt/az), all in degrees; `lst` = Local Sidereal Time; az measured North through East |
| `horizonToEq {lat,lst,alt,az}` | Horizontal → equatorial |
| `eqToEcliptic eps {ra,dec}` | Equatorial → ecliptic; `eps` = obliquity in degrees |
| `eclipticToEq eps {lon,lat}` | Ecliptic → equatorial |
| `eqToGalactic {ra,dec}` | Equatorial J2000 → galactic (IAU 1958), returns `{l,b}` |
| `galacticToEq {l,b}` | Galactic → equatorial J2000 |
| `precessEq {fromJD,toJD,ra,dec}` | IAU 1976 precession between Julian Dates |
| `refractionBennett h` | Atmospheric refraction (improved Bennett/Saemundsson) for true altitude `h` in degrees; returns arcminutes |
| `parallacticAngle {ha,dec,lat}` | Parallactic angle in degrees; `ha` = hour angle in degrees |
| `gmst jd` | Greenwich Mean Sidereal Time in degrees for Julian Date |
| `lst jd lon` | Local Sidereal Time in degrees; `lon` = East longitude in degrees |

## Worked Example

```sml
(* Observer at longitude -122° (West), latitude 37.5°, JD 2451545.0 *)
val jd  = 2451545.0
val lon = ~122.0
val lat = 37.5
val g   = Coords.gmst jd                    (* ~280.46° *)
val l   = Coords.lst jd lon                 (* GMST + lon, normalized to [0,360) *)
(* Point to Vega: ra=279.23°, dec=38.78° *)
val {alt, az} = Coords.eqToHorizon {lat=lat, lst=l, ra=279.23, dec=38.78}
```

## Scope and Limitations

- No proper motion, stellar aberration, or nutation corrections.
- Precession uses the IAU 1976 model only (Lieske et al.); good to ~0.1″ over a few centuries from J2000.
- Galactic frame is IAU 1958 (pole at RA 192.85948°, Dec 27.12825° in J2000).
- Refraction uses the improved Bennett (Saemundsson 1986) formula; valid for altitudes above ~−0.5°.

## Install / Build / Test

```
$ cd sml-coords
$ make test        # compile and run under MLton
$ make test-poly   # compile and run under Poly/ML
$ make all-tests   # both
```
