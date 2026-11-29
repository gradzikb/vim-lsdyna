*PARAMETER_LOCAL
$#    name       val
R fricDir1       0.3
R fricDir2       0.8
*CONTACT_AUTOMATIC_SURFACE_TO_SURFACE_ORTHO_FRICTION_ID
$#     cid title
         ? ?title?
$#    ssid      msid     sstyp     mstyp    sboxid    mboxid       spr       mpr
         ?         ?         ?         ?
$#      fs        fd        dc        vc       vdc    penchk        bt        dt
         ?         ?       1.0                20.0
$#     sfs       sfm       sst       mst      sfst      sfmt       fsf       vsf

$-------------------------------------------------------------------------------
$#   fs1_s     fd1_s     dc1_s     vc1_s     lc1_s    oacs_s      lcfs      lcps
 &fricDir1 &fricDir1       1.0                             1
$#   fs2_s     fd2_s     dc2_s     vc2_s     lc2_s
 &fricDir2 &fricDir2       1.0
$-------------------------------------------------------------------------------
$#   fs1_m     fd1_m     dc1_m     vc1_m     lc1_m    oacs_m      lcfm      lcpm
 &fricDir1 &fricDir1       1.0                             0
$#   fs2_m     fd2_m     dc2_m     vc2_m     lc2_m
 &fricDir2 &fricDir2       1.0
$-------------------------------------------------------------------------------
$#    soft    sofscl    lcidab    maxpar     sbopt     depth     bsort    frcfrq
         1
$#  penmax    thkopt    shlthk     snlog      isym     i2d3d    sldthk    sldstf

$#    igap    ignore    dprfac    dtstif                        flangl   cid_rcf

$#   q2tri    dtpchk     sfnbr    fnlscl    dnlscl      tcso    tiedid    shledg

$
