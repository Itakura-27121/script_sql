--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [dbo].[VG_ÝŒÉDL_U‘Ö0]
--****** ”õl         : ƒŒƒVƒs“WŠJ‹æ•ª0iƒŒƒVƒs“WŠJ‚µ‚È‚¢jê—p
--****** XV—š—ð     : Rev 14.11.5  V‹Kì¬ —é–Ø
--******              : Rev 16.2.8   ‹ŒU‘Ö“`•[“à—e•\Ž¦‘Î‰ž  by tamura
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_ÝŒÉDL_U‘Ö0') and sysstat & 0xf = 2)
	drop view VG_ÝŒÉDL_U‘Ö0
GO

CREATE VIEW VG_ÝŒÉDL_U‘Ö0

AS

/*****************************************************
                       SELECT
 *****************************************************/
SELECT S_U‘Ö“`•[.Šé‹ÆCD
     , M_Šé‹Æ.Šé‹Æ–¼Ì
     --¤¤¤ U‘ÖŒ³î•ñ ¤¤¤
     , M_U‘ÖŒ³“X•Ü.’n‹æCD AS U‘ÖŒ³’n‹æCD
     , M_U‘ÖŒ³’n‹æ.’n‹æ–¼Ì AS U‘ÖŒ³’n‹æ–¼Ì
     , M_U‘ÖŒ³“X•Ü.‹Æ‘ÔCD AS U‘ÖŒ³‹Æ‘ÔCD
     , M_U‘ÖŒ³‹Æ‘Ô.‹Æ‘Ô–¼Ì AS U‘ÖŒ³‹Æ‘Ô–¼Ì
     , S_U‘Ö“`•[.U‘ÖŒ³“X•ÜCD
     , M_U‘ÖŒ³“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD AS U‘ÖŒ³Ž©ŽÐŠÇ—“X•ÜCD
     , M_U‘ÖŒ³“X•Ü.“X•Ü–¼Ì AS U‘ÖŒ³“X•Ü–¼Ì
     , S_U‘Ö“`•[.U‘ÖŒ³•”–åCD
     , IsNull(M_U‘ÖŒ³•”–å.•”–å–¼Ì, '') AS U‘ÖŒ³•”–å–¼Ì
     , S_U‘Ö“`•[.U‘ÖŒ³‰È–ÚCD
     , IsNull(M_U‘ÖŒ³‰È–Ú.‰È–Ú–¼Ì, '') AS U‘ÖŒ³‰È–Ú–¼Ì
     --¤¤¤ U‘Öæî•ñ ¤¤¤
     , M_U‘Öæ“X•Ü.’n‹æCD AS U‘Öæ’n‹æCD
     , M_U‘Öæ’n‹æ.’n‹æ–¼Ì AS U‘Öæ’n‹æ–¼Ì
     , M_U‘Öæ“X•Ü.‹Æ‘ÔCD AS U‘Öæ‹Æ‘ÔCD
     , M_U‘Öæ‹Æ‘Ô.‹Æ‘Ô–¼Ì AS U‘Öæ‹Æ‘Ô–¼Ì
     , S_U‘Ö“`•[.U‘Öæ“X•ÜCD
     , M_U‘Öæ“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD AS U‘ÖæŽ©ŽÐŠÇ—“X•ÜCD
     , M_U‘Öæ“X•Ü.“X•Ü–¼Ì AS U‘Öæ“X•Ü–¼Ì
     , S_U‘Ö“`•[.U‘Öæ•”–åCD
     , IsNull(M_U‘Öæ•”–å.•”–å–¼Ì, '') AS U‘Öæ•”–å–¼Ì
     , S_U‘Ö“`•[.U‘Öæ‰È–ÚCD
     , IsNull(M_U‘Öæ‰È–Ú.‰È–Ú–¼Ì, '') AS U‘Öæ‰È–Ú–¼Ì
     --¤¤¤ U‘Ö“ü—Íî•ñ ¤¤¤
     , S_U‘Ö“`•[.U‘Ö“`•[”Ô†
     , IsNull(G_U‘ÖF.”­’“ú, '') AS ”­’“ú
     , S_U‘Ö“`•[.U‘Ö“ú
     , S_U‘Ö“`•[.”õl
     , G_U‘ÖF.”z‘—ÊßÀ°ÝCD
     , CASE WHEN G_U‘ÖF.”z‘—ÊßÀ°ÝCD = 0 THEN 'Šî–{”z‘—' ELSE IsNull(M_”z‘—ÊßÀ°Ý.”z‘—ÊßÀ°Ý–¼Ì, '') END AS ”z‘—ÊßÀ°Ý–¼Ì
     , NULL AS ‘¼Š¨’èU‘ÖÌ×¸Þ
     , S_U‘Ö“`•[.U‘Ö“ü—Í‹æ•ª
     , S_U‘Ö“`•[.U‘Ö“ü—Í‘ÎÛCD
     , S_U‘Ö“`•[.U‘Ö“ü—Í‘ÎÛ–¼Ì
     , S_U‘Ö“`•[.U‘Ö“ü—Í”—Ê
     , IsNull(M_’PˆÊ.’PˆÊ–¼Ì, '') AS U‘Ö“ü—Í”—Ê’PˆÊ
     , S_U‘Ö“`•[.U‘Ö“ü—Í’P‰¿
     , S_U‘Ö“`•[.U‘Ö“ü—Í‹àŠz
     , S_U‘Ö“`•[.“E—v
     --¤¤¤ oŒÉî•ñiƒŒƒVƒs“WŠJ‚µ‚È‚¢ê‡‚ÍNULL‚ðo—Íj ¤¤¤
     , Convert(Numeric(4, 0) , NULL) AS oŒÉHÞ‘å•ª—ÞCD
     , Convert(Varchar(20)   , NULL) AS oŒÉHÞ‘å•ª—Þ–¼Ì
     , Convert(Numeric(4, 0) , NULL) AS oŒÉHÞ’†•ª—ÞCD
     , Convert(Varchar(20)   , NULL) AS oŒÉHÞ’†•ª—Þ–¼Ì
     , Convert(Varchar(13)   , NULL) AS oŒÉHÞCD
     , Convert(Varchar(50)   , NULL) AS oŒÉHÞ–¼Ì
     , Convert(Numeric(1, 0) , NULL) AS oŒÉHÞ”¼»•i‹æ•ª
     , Convert(Numeric(10, 3), NULL) AS oŒÉHÞ”—Ê
     , Convert(Varchar(8)    , NULL) AS oŒÉHÞ”—Ê’PˆÊ
     , Convert(Numeric(9, 2) , NULL) AS oŒÉHÞ’P‰¿
     , Convert(Numeric(8, 0) , NULL) AS oŒÉHÞ‹àŠz
     , S_U‘Ö“`•[.XV“ú•t
     , G_U‘ÖF.‰È–ÚCD
     , M_‰È–Ú.‰È–Ú–¼Ì
     , S_U‘Ö“`•[.‘å•ª—ÞCD
     , GU‘ÖF_M_‘å•ª—Þ.‘å•ª—Þ–¼Ì
     , S_U‘Ö“`•[.’†•ª—ÞCD
     , GU‘ÖF_M_’†•ª—Þ.’†•ª—Þ–¼Ì
     , G_U‘ÖF.”[•i“ú
     , G_U‘ÖF.ƒsƒbƒLƒ“ƒO“ú
     , G_U‘ÖF.ŠÇ—”Ô†

/*****************************************************
                       FROM
 *****************************************************/
  FROM (--¤¤¤ ”¼»•iEHÞU‘Ö ¤¤¤
        SELECT S_U‘Ö“`•[HF.Šé‹ÆCD
             , S_U‘Ö“`•[HF.U‘ÖŒ³‰È–ÚCD
             , S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD
             , S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD
             , S_U‘Ö“`•[HF.U‘Öæ‰È–ÚCD
             , S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD
             , S_U‘Ö“`•[HF.U‘Öæ•”–åCD
             , S_U‘Ö“`•[HF.U‘Ö“`•[”Ô†
             , S_U‘Ö“`•[MF_HÞ.s”Ô†
             , S_U‘Ö“`•[HF.U‘Ö“ú
             , S_U‘Ö“`•[HF.”õl
             , VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.”¼»•i‹æ•ª AS U‘Ö“ü—Í‹æ•ª
             , S_U‘Ö“`•[MF_HÞ.Šé‹ÆHÞCD AS U‘Ö“ü—Í‘ÎÛCD
             , VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞ–¼Ì AS U‘Ö“ü—Í‘ÎÛ–¼Ì
             , S_U‘Ö“`•[MF_HÞ.U‘Ö”—Ê AS U‘Ö“ü—Í”—Ê
             , CASE WHEN VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.”¼»•i‹æ•ª = 1
                    THEN VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.–{•”ÝŒÉ’PˆÊ
                    ELSE CASE WHEN VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.VŽd“üæŠJŽn“ú > S_U‘Ö“`•[HF.U‘Ö“ú
                              THEN VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.’P‰¿’PˆÊ
                              ELSE VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.V’P‰¿’PˆÊ
                          END
                END AS U‘Ö“ü—Í”—Ê’PˆÊCD
             , S_U‘Ö“`•[MF_HÞ.U‘Ö’P‰¿ AS U‘Ö“ü—Í’P‰¿
             , S_U‘Ö“`•[MF_HÞ.U‘Ö‹àŠz AS U‘Ö“ü—Í‹àŠz
             , S_U‘Ö“`•[MF_HÞ.“E—v AS “E—v
             , S_U‘Ö“`•[HF.XV“ú•t
             , VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.‘å•ª—ÞCD
             , VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.’†•ª—ÞCD
          FROM S_U‘Ö“`•[HF WITH(NOLOCK)
          LEFT JOIN
               S_U‘Ö“`•[MF_HÞ WITH(NOLOCK)
            ON S_U‘Ö“`•[MF_HÞ.Šé‹ÆCD = S_U‘Ö“`•[HF.Šé‹ÆCD
           AND S_U‘Ö“`•[MF_HÞ.U‘Ö“`•[”Ô† = S_U‘Ö“`•[HF.U‘Ö“`•[”Ô†
         INNER JOIN
               VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ
            ON VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD = S_U‘Ö“`•[HF.Šé‹ÆCD
           AND VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.“X•ÜCD = S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD
           AND VG_ÝŒÉDL_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞCD = S_U‘Ö“`•[MF_HÞ.Šé‹ÆHÞCD
         WHERE S_U‘Ö“`•[HF.“ü—Í•û–@ = 1--HÞE”¼»•i
        --¤¤¤ ƒƒjƒ…[U‘Ö ¤¤¤
         UNION ALL
        SELECT S_U‘Ö“`•[HF.Šé‹ÆCD
             , S_U‘Ö“`•[HF.U‘ÖŒ³‰È–ÚCD
             , S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD
             , S_U‘Ö“`•[HF.U‘ÖŒ³•”–åCD
             , S_U‘Ö“`•[HF.U‘Öæ‰È–ÚCD
             , S_U‘Ö“`•[HF.U‘Öæ“X•ÜCD
             , S_U‘Ö“`•[HF.U‘Öæ•”–åCD
             , S_U‘Ö“`•[HF.U‘Ö“`•[”Ô†
             , S_U‘Ö“`•[MF_ÒÆ­°.s”Ô†
             , S_U‘Ö“`•[HF.U‘Ö“ú
             , S_U‘Ö“`•[HF.”õl
             , 2 AS U‘Ö“ü—Í‹æ•ª
             , S_U‘Ö“`•[MF_ÒÆ­°.ÒÆ­°CD AS U‘Ö“ü—Í‘ÎÛCD
             , IsNull(CASE WHEN VG_ÝŒÉDL_Šé‹Æ“X•ÜÒÆ­°.V—\–ñ“ú > S_U‘Ö“`•[HF.U‘Ö“ú
                           THEN VG_ÝŒÉDL_Šé‹Æ“X•ÜÒÆ­°.ÒÆ­°–¼Ì
                           ELSE VG_ÝŒÉDL_Šé‹Æ“X•ÜÒÆ­°.VÒÆ­°–¼Ì
                       END , '') AS U‘Ö“ü—Í‘ÎÛ–¼Ì
             , S_U‘Ö“`•[MF_ÒÆ­°.U‘Ö”—Ê AS U‘Ö“ü—Í”—Ê
             , NULL AS U‘Ö“ü—Í”—Ê’PˆÊCD
             , S_U‘Ö“`•[MF_ÒÆ­°.Œ´‰¿ AS U‘Ö“ü—Í’P‰¿
             , S_U‘Ö“`•[MF_ÒÆ­°.Œ´‰¿‹àŠz AS U‘Ö“ü—Í‹àŠz
             , '' AS “E—v
             , S_U‘Ö“`•[HF.XV“ú•t
             , 0 AS ‘å•ª—ÞCD
             , 0 AS ’†•ª—ÞCD
          FROM S_U‘Ö“`•[HF WITH(NOLOCK)
          LEFT JOIN
               S_U‘Ö“`•[MF_ÒÆ­° WITH(NOLOCK)
            ON S_U‘Ö“`•[MF_ÒÆ­°.Šé‹ÆCD = S_U‘Ö“`•[HF.Šé‹ÆCD
           AND S_U‘Ö“`•[MF_ÒÆ­°.U‘Ö“`•[”Ô† = S_U‘Ö“`•[HF.U‘Ö“`•[”Ô†
          LEFT JOIN
               VG_ÝŒÉDL_Šé‹Æ“X•ÜÒÆ­°
            ON VG_ÝŒÉDL_Šé‹Æ“X•ÜÒÆ­°.Šé‹ÆCD = S_U‘Ö“`•[HF.Šé‹ÆCD
           AND VG_ÝŒÉDL_Šé‹Æ“X•ÜÒÆ­°.“X•ÜCD = S_U‘Ö“`•[HF.U‘ÖŒ³“X•ÜCD
           AND VG_ÝŒÉDL_Šé‹Æ“X•ÜÒÆ­°.ÒÆ­°CD = S_U‘Ö“`•[MF_ÒÆ­°.ÒÆ­°CD
         WHERE S_U‘Ö“`•[HF.“ü—Í•û–@ = 2--ÒÆ­°
       ) S_U‘Ö“`•[

/*****************************************************
                       JOIN
 *****************************************************/

--¤¤¤ U‘ÖŒ³î•ñŽæ“¾ ¤¤¤
  LEFT JOIN
       M_“X•Ü M_U‘ÖŒ³“X•Ü WITH(NOLOCK)
    ON M_U‘ÖŒ³“X•Ü.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘ÖŒ³“X•Ü.“X•ÜCD = S_U‘Ö“`•[.U‘ÖŒ³“X•ÜCD
  LEFT JOIN
       M_“X•ÜÚ× M_U‘ÖŒ³“X•ÜÚ× WITH(NOLOCK)
    ON M_U‘ÖŒ³“X•ÜÚ×.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘ÖŒ³“X•ÜÚ×.“X•ÜCD = S_U‘Ö“`•[.U‘ÖŒ³“X•ÜCD
  LEFT JOIN
       M_•”–å M_U‘ÖŒ³•”–å WITH(NOLOCK)
    ON M_U‘ÖŒ³•”–å.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘ÖŒ³•”–å.“X•ÜCD = S_U‘Ö“`•[.U‘ÖŒ³“X•ÜCD
   AND M_U‘ÖŒ³•”–å.•”–åCD = S_U‘Ö“`•[.U‘ÖŒ³•”–åCD
  LEFT JOIN
       M_‹Æ‘Ô M_U‘ÖŒ³‹Æ‘Ô WITH(NOLOCK)
    ON M_U‘ÖŒ³‹Æ‘Ô.Šé‹ÆCD = M_U‘ÖŒ³“X•Ü.Šé‹ÆCD
   AND M_U‘ÖŒ³‹Æ‘Ô.‹Æ‘ÔCD = M_U‘ÖŒ³“X•Ü.‹Æ‘ÔCD
  LEFT JOIN
       M_’n‹æ M_U‘ÖŒ³’n‹æ WITH(NOLOCK)
    ON M_U‘ÖŒ³’n‹æ.Šé‹ÆCD = M_U‘ÖŒ³“X•Ü.Šé‹ÆCD
   AND M_U‘ÖŒ³’n‹æ.’n‹æCD = M_U‘ÖŒ³“X•Ü.’n‹æCD
  LEFT JOIN
       M_‰È–Ú M_U‘ÖŒ³‰È–Ú WITH(NOLOCK)
    ON M_U‘ÖŒ³‰È–Ú.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘ÖŒ³‰È–Ú.‰È–ÚCD = S_U‘Ö“`•[.U‘ÖŒ³‰È–ÚCD

--¤¤¤ U‘Öæî•ñŽæ“¾ ¤¤¤
  LEFT JOIN
       M_“X•Ü M_U‘Öæ“X•Ü WITH(NOLOCK)
    ON M_U‘Öæ“X•Ü.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘Öæ“X•Ü.“X•ÜCD = S_U‘Ö“`•[.U‘Öæ“X•ÜCD
  LEFT JOIN
       M_“X•ÜÚ× M_U‘Öæ“X•ÜÚ× WITH(NOLOCK)
    ON M_U‘Öæ“X•ÜÚ×.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘Öæ“X•ÜÚ×.“X•ÜCD = S_U‘Ö“`•[.U‘Öæ“X•ÜCD
  LEFT JOIN
       M_•”–å M_U‘Öæ•”–å WITH(NOLOCK)
    ON M_U‘Öæ•”–å.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘Öæ•”–å.“X•ÜCD = S_U‘Ö“`•[.U‘Öæ“X•ÜCD
   AND M_U‘Öæ•”–å.•”–åCD = S_U‘Ö“`•[.U‘Öæ•”–åCD
  LEFT JOIN
       M_‹Æ‘Ô M_U‘Öæ‹Æ‘Ô WITH(NOLOCK)
    ON M_U‘Öæ‹Æ‘Ô.Šé‹ÆCD = M_U‘Öæ“X•Ü.Šé‹ÆCD
   AND M_U‘Öæ‹Æ‘Ô.‹Æ‘ÔCD = M_U‘Öæ“X•Ü.‹Æ‘ÔCD
  LEFT JOIN
       M_’n‹æ M_U‘Öæ’n‹æ WITH(NOLOCK)
    ON M_U‘Öæ’n‹æ.Šé‹ÆCD = M_U‘Öæ“X•Ü.Šé‹ÆCD
   AND M_U‘Öæ’n‹æ.’n‹æCD = M_U‘Öæ“X•Ü.’n‹æCD
  LEFT JOIN
       M_‰È–Ú M_U‘Öæ‰È–Ú WITH(NOLOCK)
    ON M_U‘Öæ‰È–Ú.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_U‘Öæ‰È–Ú.‰È–ÚCD = S_U‘Ö“`•[.U‘Öæ‰È–ÚCD
  
--¤¤¤ ”­’î•ñ‚ðŽæ“¾ ¤¤¤
  LEFT JOIN
       (SELECT DISTINCT
               Šé‹ÆCD
             , U‘Ö“`•[”Ô†
             , s”Ô†
             , ”­’“ú
             , ”z‘—ÊßÀ°ÝCD
             , ‰È–ÚCD
             , ”[•i“ú
             , ƒsƒbƒLƒ“ƒO“ú
             , ŠÇ—”Ô†
          FROM G_U‘ÖF WITH(NOLOCK)
       ) G_U‘ÖF
    ON G_U‘ÖF.Šé‹ÆCD       = S_U‘Ö“`•[.Šé‹ÆCD
   AND G_U‘ÖF.U‘Ö“`•[”Ô† = S_U‘Ö“`•[.U‘Ö“`•[”Ô†
   AND G_U‘ÖF.s”Ô†       = S_U‘Ö“`•[.s”Ô†
  LEFT JOIN
       M_”z‘—ÊßÀ°Ý WITH(NOLOCK)
    ON M_”z‘—ÊßÀ°Ý.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
   AND M_”z‘—ÊßÀ°Ý.”z‘—ÊßÀ°ÝCD = G_U‘ÖF.”z‘—ÊßÀ°ÝCD
  LEFT JOIN
       M_‰È–Ú WITH(NOLOCK)
    ON M_‰È–Ú.Šé‹ÆCD = G_U‘ÖF.Šé‹ÆCD
   AND M_‰È–Ú.‰È–ÚCD = G_U‘ÖF.‰È–ÚCD
  LEFT JOIN
       M_‘å•ª—Þ AS GU‘ÖF_M_‘å•ª—Þ WITH(NOLOCK)
    ON GU‘ÖF_M_‘å•ª—Þ.Šé‹ÆCD   = S_U‘Ö“`•[.Šé‹ÆCD
   AND GU‘ÖF_M_‘å•ª—Þ.‘å•ª—ÞCD = S_U‘Ö“`•[.‘å•ª—ÞCD
  LEFT JOIN
       M_’†•ª—Þ AS GU‘ÖF_M_’†•ª—Þ WITH(NOLOCK)
    ON GU‘ÖF_M_’†•ª—Þ.Šé‹ÆCD   = S_U‘Ö“`•[.Šé‹ÆCD
   AND GU‘ÖF_M_’†•ª—Þ.‘å•ª—ÞCD = S_U‘Ö“`•[.‘å•ª—ÞCD
   AND GU‘ÖF_M_’†•ª—Þ.’†•ª—ÞCD = S_U‘Ö“`•[.’†•ª—ÞCD

--¤¤¤ ‚»‚Ì‘¼ƒ}ƒXƒ^‚ðŽæ“¾ ¤¤¤
  LEFT JOIN
       M_Šé‹Æ WITH(NOLOCK)
    ON M_Šé‹Æ.Šé‹ÆCD = S_U‘Ö“`•[.Šé‹ÆCD
  LEFT JOIN
       M_’PˆÊ WITH(NOLOCK)
    ON M_’PˆÊ.’PˆÊCD = S_U‘Ö“`•[.U‘Ö“ü—Í”—Ê’PˆÊCD

/*****************************************************
                       WHERE
 *****************************************************/



GO

