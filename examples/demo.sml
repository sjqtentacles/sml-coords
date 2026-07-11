(* demo.sml - worked example: sidereal time, then equatorial <-> horizontal
   <-> ecliptic <-> galactic round trips, IAU 1976 precession, atmospheric
   refraction, and parallactic angle, for a fixed observer and star (Vega) at
   J2000. Deterministic: no wall-clock, no randomness, fixed-digit real
   formatting so MLton and Poly/ML agree byte-for-byte. *)

structure C = Coords

fun fmt n x =
  let val x' = if Real.== (x, 0.0) then 0.0 else x
  in Real.fmt (StringCvt.FIX (SOME n)) x' end

val jd  = 2451545.0   (* J2000.0 *)
val lon = ~122.0      (* observer longitude, degrees East (West negative) *)
val lat = 37.5        (* observer latitude, degrees *)
val ra  = 279.23      (* Vega *)
val dec = 38.78

val () = print "sml-coords worked example\n"
val () = print "observer: lon=-122.0 lat=37.5, JD 2451545.0 (J2000)\n"
val () = print "star: Vega ra=279.23 dec=38.78\n\n"

val () = print ("obliquity J2000 (deg)   = " ^ fmt 4 C.obliquityJ2000 ^ "\n")

val g = C.gmst jd
val l = C.lst jd lon
val () = print ("GMST (deg)              = " ^ fmt 4 g ^ "\n")
val () = print ("LST  (deg)              = " ^ fmt 4 l ^ "\n")

val {alt, az} = C.eqToHorizon {lat=lat, lst=l, ra=ra, dec=dec}
val () = print ("eqToHorizon alt,az      = " ^ fmt 4 alt ^ ", " ^ fmt 4 az ^ "\n")

val {ra=ra1, dec=dec1} = C.horizonToEq {lat=lat, lst=l, alt=alt, az=az}
val () = print ("horizonToEq round-trip  = " ^ fmt 4 ra1 ^ ", " ^ fmt 4 dec1 ^ "\n")

val {lon=elon, lat=elat} = C.eqToEcliptic C.obliquityJ2000 {ra=ra, dec=dec}
val () = print ("eqToEcliptic lon,lat    = " ^ fmt 4 elon ^ ", " ^ fmt 4 elat ^ "\n")

val {ra=ra2, dec=dec2} = C.eclipticToEq C.obliquityJ2000 {lon=elon, lat=elat}
val () = print ("eclipticToEq round-trip = " ^ fmt 4 ra2 ^ ", " ^ fmt 4 dec2 ^ "\n")

val {l=gl, b=gb} = C.eqToGalactic {ra=ra, dec=dec}
val () = print ("eqToGalactic l,b        = " ^ fmt 4 gl ^ ", " ^ fmt 4 gb ^ "\n")

val {ra=ra3, dec=dec3} = C.galacticToEq {l=gl, b=gb}
val () = print ("galacticToEq round-trip = " ^ fmt 4 ra3 ^ ", " ^ fmt 4 dec3 ^ "\n")

val {ra=rap, dec=decp} = C.precessEq {fromJD=jd, toJD=jd + 18262.5, ra=ra, dec=dec}
val () = print ("precessEq +50y ra,dec   = " ^ fmt 4 rap ^ ", " ^ fmt 4 decp ^ "\n")

val refr = C.refractionBennett alt
val () = print ("refractionBennett(alt)  = " ^ fmt 4 refr ^ " arcmin\n")

val ha = C.norm360 (l - ra)
val pa = C.parallacticAngle {ha=ha, dec=dec, lat=lat}
val () = print ("parallacticAngle        = " ^ fmt 4 pa ^ " deg\n")
