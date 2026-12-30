signature COORDS =
sig
  (* Obliquity of ecliptic at J2000 in degrees *)
  val obliquityJ2000 : real

  (* Local degree helpers *)
  val deg2rad : real -> real
  val rad2deg : real -> real
  (* Normalize angle to [0,360); NaN for NaN and the infinities *)
  val norm360  : real -> real

  (* Equatorial (RA/Dec in degrees) <-> Horizontal (alt/az in degrees)
     lat = observer latitude in degrees; lst = local sidereal time in degrees;
     ra/dec in degrees; alt = altitude (elevation) in degrees; az = azimuth
     measured from North through East *)
  val eqToHorizon  : {lat:real, lst:real, ra:real, dec:real} -> {alt:real, az:real}
  val horizonToEq  : {lat:real, lst:real, alt:real, az:real} -> {ra:real, dec:real}

  (* Equatorial <-> Ecliptic; eps = obliquity in degrees *)
  val eqToEcliptic  : real -> {ra:real, dec:real} -> {lon:real, lat:real}
  val eclipticToEq  : real -> {lon:real, lat:real} -> {ra:real, dec:real}

  (* Equatorial J2000 <-> Galactic (IAU 1958):
     galactic pole: ra=192.85948 dec=27.12825; ascending node lon=122.93192 *)
  val eqToGalactic  : {ra:real, dec:real} -> {l:real, b:real}
  val galacticToEq  : {l:real, b:real} -> {ra:real, dec:real}

  (* IAU 1976 precession: precess equatorial coords from fromJD to toJD *)
  val precessEq : {fromJD:real, toJD:real, ra:real, dec:real} -> {ra:real, dec:real}

  (* Improved Bennett atmospheric refraction: true altitude in degrees -> correction in arcminutes *)
  val refractionBennett : real -> real

  (* Parallactic angle in degrees: {ha=hour angle, dec=declination, lat=latitude} all degrees *)
  val parallacticAngle : {ha:real, dec:real, lat:real} -> real

  (* Greenwich Mean Sidereal Time in degrees for Julian Date *)
  val gmst : real -> real

  (* Local Sidereal Time in degrees: jd, observer longitude in degrees (East positive) *)
  val lst  : real -> real -> real
end
