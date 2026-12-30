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

    val () = section "precession direction (Meeus example 21.b, theta Persei)"
    val jd2028 = 2462088.69
    val {ra=rm,dec=dm} =
      Coords.precessEq {fromJD=2451545.0, toJD=jd2028, ra=41.054063, dec=49.227750}
    val () = close "J2000 -> 2028 Nov 13.19 ra" 41.547214 rm 2e~6
    val () = close "J2000 -> 2028 Nov 13.19 dec" 49.348483 dm 2e~6
    val {ra=rb,dec=db} = Coords.precessEq {fromJD=jd2028, toJD=2451545.0, ra=rm, dec=dm}
    val () = close "forward then back ra" 41.054063 rb 1e~6
    val () = close "forward then back dec" 49.227750 db 1e~6

    val () = section "norm360 stays in [0,360)"
    val () = close "norm360 0" 0.0 (Coords.norm360 0.0) 0.0
    val () = close "norm360 360" 0.0 (Coords.norm360 360.0) 0.0
    val () = close "norm360 -360" 0.0 (Coords.norm360 ~360.0) 0.0
    val () = close "norm360 -1e-20" 0.0 (Coords.norm360 ~1E~20) 0.0
    val () = close "norm360 -1e-14" 0.0 (Coords.norm360 ~1E~14) 0.0
    val () = close "norm360 -1e-12 is just below 360" 360.0 (Coords.norm360 ~1E~12) 1e~11
    val () = check "norm360 -1e-12 < 360" (Coords.norm360 ~1E~12 < 360.0)
    val () = close "norm360 1e12" 280.0 (Coords.norm360 1E12) 0.0
    val () = close "norm360 -1e12" 80.0 (Coords.norm360 ~1E12) 0.0
    val () = check "norm360 of huge values is in range"
      (List.all (fn x => let val r = Coords.norm360 x in r >= 0.0 andalso r < 360.0 end)
                [1E17, ~1E17, 1E30, ~1E30, 1E300, ~1E300])
    val inf = 1E300 * 1E300
    val () = check "norm360 of NaN and infinities is NaN, not an exception"
      (List.all (fn x => Real.isNan (Coords.norm360 x)) [inf, ~inf, inf - inf])
    val {az=azS,...} = Coords.eqToHorizon {lat=51.5, lst=180.0, ra=0.0, dec=30.0}
    val () = close "az due north is 0, not 360" 0.0 azS 1e~9
    val {lon=lonE,...} = Coords.eqToEcliptic eps {ra=360.0, dec=0.0}
    val () = close "lon at ra 360 is 0, not 360" 0.0 lonE 1e~9

    val () = section "altitude and latitude at the poles are never NaN"
    (* every 0.01 degrees: the product sums round past 1 at some of them *)
    fun everyLat f = List.all (fn i => f (Real.fromInt i / 100.0)) (List.tabulate (9001, fn i => i))
    fun near e a = Real.abs (e - a) <= 1e~5
    val () = check "zenith altitude is 90"
      (everyLat (fn d => near 90.0 (#alt (Coords.eqToHorizon {lat=d, lst=0.0, ra=0.0, dec=d}))))
    val () = check "nadir altitude is -90"
      (everyLat (fn d => near ~90.0 (#alt (Coords.eqToHorizon {lat=d, lst=180.0, ra=0.0, dec= ~d}))))
    val () = check "horizonToEq pole"
      (everyLat (fn d => near 90.0 (#dec (Coords.horizonToEq {lat=d, lst=0.0, alt=d, az=0.0}))))
    val () = check "eqToEcliptic pole, any obliquity"
      (everyLat (fn e => near 90.0 (#lat (Coords.eqToEcliptic e {ra=270.0, dec=90.0 - e}))))
    val () = check "eclipticToEq pole, any obliquity"
      (everyLat (fn e => near 90.0 (#dec (Coords.eclipticToEq e {lon=90.0, lat=90.0 - e}))))
    val () = close "galactic pole to 1e-5" 90.0 bPole 1e~5
    val () = close "galacticToEq of the celestial pole" 90.0
      (#dec (Coords.galacticToEq {l=122.93192, b=27.12825})) 1e~5
    val () = check "precessed pole is not NaN"
      (everyLat (fn d => not (Real.isNan (#dec (Coords.precessEq
         {fromJD=2451545.0, toJD=2451545.0, ra=d, dec=90.0})))))

  in Harness.run () end
end
