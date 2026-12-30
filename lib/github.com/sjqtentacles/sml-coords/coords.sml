structure Coords :> COORDS =
struct
  val obliquityJ2000 = 23.4392911

  fun deg2rad x = x * Math.pi / 180.0
  fun rad2deg x = x * 180.0 / Math.pi

  fun norm360 x =
    let val r = x - 360.0 * Real.realFloor (x / 360.0)
    in
      (* rounding can leave r outside [0,360): a full turn for a tiny negative x,
         more than that once x has no fraction bits left. NaN and the infinities
         end in the last branch as NaN. *)
      if r >= 360.0 orelse r <= ~360.0 then norm360 r
      else if r < 0.0 then
        let val r' = r + 360.0 in if r' >= 360.0 then 0.0 else r' end
      else r
    end

  (* Math.asin of a sine that rounding may have pushed just past 1 or -1, where
     Math.asin is NaN *)
  fun asinClamped s =
    Math.asin (if s > 1.0 then 1.0 else if s < ~1.0 then ~1.0 else s)

  (* IAU 1958 galactic pole in J2000 equatorial *)
  val alphaGP = 192.85948
  val deltaGP = 27.12825
  val lNCP    = 122.93192  (* galactic longitude of North Celestial Pole *)

  fun eqToHorizon {lat, lst, ra, dec} =
    let val h    = deg2rad (lst - ra)
        val latR = deg2rad lat
        val decR = deg2rad dec
        val sinAlt = Math.sin latR * Math.sin decR
                   + Math.cos latR * Math.cos decR * Math.cos h
        val alt = rad2deg (asinClamped sinAlt)
        val az  = rad2deg (Math.atan2
                    (~(Math.sin h) * Math.cos decR,
                     Math.sin decR * Math.cos latR
                     - Math.cos h * Math.cos decR * Math.sin latR))
    in {alt = alt, az = norm360 az} end

  fun horizonToEq {lat, lst, alt, az} =
    let val latR = deg2rad lat
        val altR = deg2rad alt
        val azR  = deg2rad az
        val sinDec = Math.sin latR * Math.sin altR
                   + Math.cos latR * Math.cos altR * Math.cos azR
        val dec = rad2deg (asinClamped sinDec)
        val h   = rad2deg (Math.atan2
                    (~(Math.cos altR) * Math.sin azR,
                     Math.cos latR * Math.sin altR
                     - Math.sin latR * Math.cos altR * Math.cos azR))
        val ra  = norm360 (lst - h)
    in {ra = ra, dec = dec} end

  fun eqToEcliptic eps {ra, dec} =
    let val epsR = deg2rad eps
        val raR  = deg2rad ra
        val decR = deg2rad dec
        val lon  = rad2deg (Math.atan2
                     (Math.sin raR * Math.cos epsR
                      + Math.tan decR * Math.sin epsR,
                      Math.cos raR))
        val lat  = rad2deg (asinClamped
                     (Math.sin decR * Math.cos epsR
                      - Math.cos decR * Math.sin epsR * Math.sin raR))
    in {lon = norm360 lon, lat = lat} end

  fun eclipticToEq eps {lon, lat} =
    let val epsR = deg2rad eps
        val lonR = deg2rad lon
        val latR = deg2rad lat
        val ra   = rad2deg (Math.atan2
                     (Math.sin lonR * Math.cos epsR
                      - Math.tan latR * Math.sin epsR,
                      Math.cos lonR))
        val dec  = rad2deg (asinClamped
                     (Math.sin latR * Math.cos epsR
                      + Math.cos latR * Math.sin epsR * Math.sin lonR))
    in {ra = norm360 ra, dec = dec} end

  fun eqToGalactic {ra, dec} =
    let val a    = deg2rad (ra - alphaGP)
        val dGP  = deg2rad deltaGP
        val decR = deg2rad dec
        val sinb = Math.sin decR * Math.sin dGP
                 + Math.cos decR * Math.cos dGP * Math.cos a
        val b    = rad2deg (asinClamped sinb)
        val y    = Math.cos decR * Math.sin a
        val x    = Math.sin decR * Math.cos dGP
                 - Math.cos decR * Math.sin dGP * Math.cos a
        val l    = norm360 (lNCP - rad2deg (Math.atan2 (y, x)))
    in {l = l, b = b} end

  fun galacticToEq {l, b} =
    let val lc   = deg2rad (lNCP - l)
        val dGP  = deg2rad deltaGP
        val bR   = deg2rad b
        val sinDec = Math.sin bR * Math.sin dGP
                   + Math.cos bR * Math.cos dGP * Math.cos lc
        val dec  = rad2deg (asinClamped sinDec)
        val y'   = Math.cos bR * Math.sin lc
        val x'   = Math.sin bR * Math.cos dGP
                 - Math.cos bR * Math.sin dGP * Math.cos lc
        val ra   = norm360 (alphaGP + rad2deg (Math.atan2 (y', x')))
    in {ra = ra, dec = dec} end

  val arcsecToRad = Math.pi / (180.0 * 3600.0)

  fun precessEq {fromJD, toJD, ra, dec} =
    let val t1 = (fromJD - 2451545.0) / 36525.0
        val dT = (toJD - fromJD) / 36525.0
        (* Lieske et al. 1977 (Meeus 21.2) *)
        val lin = 2306.2181 + 1.39656 * t1 - 0.000139 * t1 * t1
        val zetaA  = (lin * dT
                      + (0.30188 - 0.000344 * t1) * dT * dT
                      + 0.017998 * dT * dT * dT) * arcsecToRad
        val zA     = (lin * dT
                      + (1.09468 + 0.000066 * t1) * dT * dT
                      + 0.018203 * dT * dT * dT) * arcsecToRad
        val thetaA = ((2004.3109 - 0.85330 * t1 - 0.000217 * t1 * t1) * dT
                      - (0.42665 + 0.000217 * t1) * dT * dT
                      - 0.041833 * dT * dT * dT) * arcsecToRad
        (* Direction cosines of input *)
        val ra_r  = deg2rad ra
        val dec_r = deg2rad dec
        val cx = Math.cos dec_r * Math.cos ra_r
        val cy = Math.cos dec_r * Math.sin ra_r
        val cz = Math.sin dec_r
        (* Step 1: right ascension + zeta *)
        val cosZ = Math.cos zetaA
        val sinZ = Math.sin zetaA
        val x1 = cx * cosZ - cy * sinZ
        val y1 = cx * sinZ + cy * cosZ
        val z1 = cz
        (* Step 2: tilt by theta about the y axis *)
        val cosT = Math.cos thetaA
        val sinT = Math.sin thetaA
        val x2 = x1 * cosT - z1 * sinT
        val y2 = y1
        val z2 = x1 * sinT + z1 * cosT
        (* Step 3: right ascension + zA *)
        val cosZA = Math.cos zA
        val sinZA = Math.sin zA
        val x3 = x2 * cosZA - y2 * sinZA
        val y3 = x2 * sinZA + y2 * cosZA
        val z3 = z2
        val newDec = rad2deg (asinClamped z3)
        val newRa  = norm360 (rad2deg (Math.atan2 (y3, x3)))
    in {ra = newRa, dec = newDec} end

  (* Saemundsson (improved Bennett) refraction formula *)
  fun refractionBennett h =
    let val arg = h + 10.3 / (h + 5.11)
    in 1.02 / Math.tan (deg2rad arg) end

  fun parallacticAngle {ha, dec, lat} =
    let val haR  = deg2rad ha
        val decR = deg2rad dec
        val latR = deg2rad lat
    in rad2deg (Math.atan2
         (Math.sin haR,
          Math.tan latR * Math.cos decR - Math.sin decR * Math.cos haR))
    end

  fun gmst jd =
    norm360 (280.46061837 + 360.98564736629 * (jd - 2451545.0))

  fun lst jd lon = norm360 (gmst jd + lon)
end
