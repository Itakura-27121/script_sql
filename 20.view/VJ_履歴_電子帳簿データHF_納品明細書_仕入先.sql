if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VJ_—š—ð_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VJ_—š—ð_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [VJ_—š—ð_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ]
 *  ”õl        : VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ‚ðŽQl
 *  XV—š—ð    : Rev 24.11.14  V2A9-868 ”[•i–¾×‘‚Ì‰ü³“dŽq’ •ë•Û‘¶–@‘Î‰žis-1257j by ŽR‰º
 ************************************************************************/

CREATE     VIEW VJ_—š—ð_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ
AS

SELECT HF1.Šé‹ÆCD
     , HF1.Šé‹Æ“`•[”Ô†
     , HF2.“X•ÜCD
     , HF2.•”–åCD
     , HF2.Žd“üæCD
     , HF2.‰c‹ÆŠCD
     , HF2.‰È–ÚCD
     , HF2.”­’“ú
     , HF2.”[•i“ú AS o‰×“ú
     , HF1.”„ã“ú
     , HF2.“`•[‹æ•ª
     , HF2.“`•[”­s‹æ•ª
     , HF1.”õl
     , HF1.•Ô•iŒ³”NŒŽ
     , HF1.‹ŒÅ—¦Ì×¸Þ
     , HF2.o‰×Šm’èÌ×¸Þ
     , HF2.XVÌ×¸Þ
     , HF2.”z‘—ÊßÀ°ÝCD
     , HF1.Á”ïÅ—¦
     , HF1.Á”ïÅ—¦_ŒyŒ¸
	 , HF1.‰ü’ù”Ô†
     , HF1.Õ°»ÞID
	 , HF1.XV“ú•t
     --¥¥¥ “dŽq’ •ë•Û‘¶‚³‚ê‚Ä‚¢‚éƒ}ƒXƒ^ƒf[ƒ^ ¥¥¥
     , HF2.MST_Šé‹Æ–¼
     , HF2.MST_“X•Ü–¼
     , HF2.MST_•”–å–¼
     , HF2.MST_Žd“üæ–¼
     , HF2.MST_‰c‹ÆŠ–¼
     , HF2.MST_‰È–Ú–¼
     , HF2.MST_”[•iæ–¼
     , HF2.MST_”[•iæZŠ
     , HF2.MST_“KŠi¿‹‘”­sŽ–‹ÆŽÒ”Ô†
     , HF2.MST_Á”ïÅŒvŽZ•û–@‹æ•ª
     , HF2.MST_Á”ïÅŒvŽZ‹æ•ª
     , HF2.MST_FCµ°Å°Šé‹Æ—DæÌ×¸Þ
     , HF2.MST_FCµ°Å°Šé‹ÆCD
     , HF2.MST_FCµ°Å°Šé‹Æ–¼
     --¥¥¥ “X•Ü“`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz                                                                                                                                             )      AS “X•Ü“`•[‹àŠz_“àÅž
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_”ñ‰ÛÅ‘ÎÛ
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                                                         )      AS “X•Ü“`•[‹àŠz_ŠOÅ‘ÎÛ
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_ŠOÅÁ”ïÅ
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_“àÅÁ”ïÅ
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz - HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                )      AS “X•Ü“`•[‹àŠz_Å”²
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                          )      AS “X•Ü“`•[‹àŠz_Á”ïÅ
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                )      AS “X•Ü“`•[‹àŠz_Åž
     --¤¤¤ •W€Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ - HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                      )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Åž
     --¤¤¤ ŒyŒ¸Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ - HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                      )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Åž
     --¤¤¤ ‹ŒÅ—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                               )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz                                                                                               )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz - HF1.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz - HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                         )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + HF1.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz - HF1.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                         )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Åž
     --¥¥¥ “`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF2.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[‡Œv‹àŠz                                                                                                                                                 )      AS “`•[‹àŠz_“àÅž
  FROM J_—š—ð_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ HF1
  INNER JOIN J_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ HF2
  ON HF1.Šé‹ÆCD = HF2.Šé‹ÆCD
  AND HF1.Šé‹Æ“`•[”Ô† = HF2.Šé‹Æ“`•[”Ô†

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

