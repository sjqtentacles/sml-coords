structure Tests =
struct
  open Harness
  fun close name e a eps = check name (Real.abs (e - a) <= eps)

  fun run () =
  let
    val () = section "degree helpers"
    val () = close "deg2rad pi" (Math.pi) (Coords.deg2rad 180.0) 1e~12
    val () = close "rad2deg pi" (180.0) (Coords.rad2deg Math.pi) 1e~12
    val () = close "norm360 370" (10.0) (Coords.norm360 370.0) 1e~12
    val () = close "norm360 -10" (350.0) (Coords.norm360 (~10.0)) 1e~12

    val () = section "eqToHorizon round-trip"
    val ra0 = 45.0 val dec0 = 30.0 val lat0 = 51.5 val lst0 = 90.0
    val {alt,az} = Coords.eqToHorizon {lat=lat0,lst=lst0,ra=ra0,dec=dec0}
    val {ra=ra1,dec=dec1} = Coords.horizonToEq {lat=lat0,lst=lst0,alt=alt,az=az}
    val () = close "round-trip ra" ra0 ra1 1e~8
    val () = close "round-trip dec" dec0 dec1 1e~8

    val () = section "eqToEcliptic round-trip"
    val eps = Coords.obliquityJ2000
    val {lon,lat} = Coords.eqToEcliptic eps {ra=120.0,dec=45.0}
    val {ra=ra2,dec=dec2} = Coords.eclipticToEq eps {lon=lon,lat=lat}
    val () = close "ecliptic round-trip ra" 120.0 ra2 1e~8
    val () = close "ecliptic round-trip dec" 45.0 dec2 1e~8

    val () = section "GMST at J2000"
    val g = Coords.gmst 2451545.0
    val () = close "GMST J2000" 280.46062 g 0.01

    val () = section "galactic pole -> b=90"
    val {l=_,b=bPole} = Coords.eqToGalactic {ra=192.85948, dec=27.12825}
    val () = close "galactic pole b=90" 90.0 bPole 0.01

    val () = section "galactic Vega"
    val {l=lV,b=bV} = Coords.eqToGalactic {ra=279.23473, dec=38.78369}
    val () = close "Vega l" 67.45 lV 0.1
    val () = close "Vega b" 19.24 bV 0.1

    val () = section "Bennett refraction"
    val r0 = Coords.refractionBennett 0.0
    val () = close "Bennett h=0 ~28.5 arcmin" 28.5 r0 1.5
    val rHigh = Coords.refractionBennett 45.0
    val () = close "Bennett h=45 ~1 arcmin" 1.0 rHigh 0.3

    val () = section "precession identity"
    val {ra=rp,dec=dp} = Coords.precessEq {fromJD=2451545.0, toJD=2451545.0, ra=120.0, dec=45.0}
    val () = close "precess identity ra" 120.0 rp 1e~6
    val () = close "precess identity dec" 45.0 dp 1e~6

  in Harness.run () end
end
