if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ]
 *  ”õl        : VS_“üo‰×—\’è“`•[HF‚ðŽQl
 *  XV—š—ð    : Rev 24.11.14  V2A9-868 ”[•i–¾×‘‚Ì‰ü³“dŽq’ •ë•Û‘¶–@‘Î‰žis-1257j by ŽR‰º
 ************************************************************************/

CREATE     VIEW VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ
AS

SELECT HF5.Šé‹ÆCD
     , HF5.Šé‹Æ“`•[”Ô†
     , ISNULL(HF1.Œ³Šé‹Æ“`•[”Ô†, HF3.Œ³Šé‹Æ“`•[”Ô†) AS Œ³Šé‹Æ“`•[”Ô†
     , ISNULL(HF1.Žd“üæ“`•[”Ô†, HF3.Žd“üæŠé‹Æ“`•[”Ô†) AS Žd“üæŠé‹Æ“`•[”Ô†
     , HF5.“X•ÜCD
     , HF5.•”–åCD
     , HF5.Žd“üæCD
     , HF5.‰c‹ÆŠCD
     , HF5.‰È–ÚCD
     , HF5.”­’“ú
     , HF5.”[•i“ú AS o‰×“ú
     , HF5.”„ã“ú
     , ISNULL(HF1.ŒŸ•i‹æ•ª, HF3.ŒŸ•i‹æ•ª) AS ŒŸ•i‹æ•ª
     , HF5.“`•[‹æ•ª
     , ISNULL(HF1.Žx•¥‹æ•ª, HF3.Žx•¥‹æ•ª) AS Žx•¥‹æ•ª
	 , HF3.Šm’è“úŽž
     , HF1.o‰×Šm’èÌ×¸Þ
     , HF1.o‰×C³Ì×¸Þ
     , HF1.ŒŸ•iÌ×¸Þ
     , HF1.–¾×Œ”
     , ISNULL(HF1.“`•[”­s‹æ•ª, HF3.“`•[”­s‹æ•ª) AS “`•[”­s‹æ•ª
     , HF1.ŒŸ•i“úŽž
     , ISNULL(HF1.XVÌ×¸Þ, HF3.XVÌ×¸Þ) AS XVÌ×¸Þ
	 , HF5.”õl
     , ISNULL(HF1.“E—vÝ’è, HF3.“E—vÝ’è) AS “E—vÝ’è
     , HF5.•Ô•iŒ³”NŒŽ
     , ISNULL(HF1.‹ŒÅ—¦Ì×¸Þ, HF3.‹ŒÅ—¦Ì×¸Þ) AS ‹ŒÅ—¦Ì×¸Þ
     , ISNULL(HF2.”z‘—ÊßÀ°ÝCD, HF4.”z‘—ÊßÀ°ÝCD) AS ”z‘—ÊßÀ°ÝCD
     , ISNULL(HF2.Ëß¯·Ý¸Þ“ú, HF4.Ëß¯·Ý¸Þ“ú) AS Ëß¯·Ý¸Þ“ú
     , HF2.’Ç‰Á”z‘—‹æ•ª
     , HF5.Á”ïÅ—¦
     , HF5.Á”ïÅ—¦_ŒyŒ¸
     --¥¥¥ “dŽq’ •ë•Û‘¶‚³‚ê‚Ä‚¢‚éƒ}ƒXƒ^ƒf[ƒ^ ¥¥¥
     , HF5.MST_Šé‹Æ–¼
     , HF5.MST_“X•Ü–¼
     , HF5.MST_•”–å–¼
     , HF5.MST_Žd“üæ–¼
     , HF5.MST_‰c‹ÆŠ–¼
     , HF5.MST_‰È–Ú–¼
     , HF5.MST_”[•iæ–¼
     , HF5.MST_”[•iæZŠ
     , HF5.MST_“KŠi¿‹‘”­sŽ–‹ÆŽÒ”Ô†
     , HF5.MST_Á”ïÅŒvŽZ•û–@‹æ•ª
     , HF5.MST_Á”ïÅŒvŽZ‹æ•ª
     , HF5.MST_FCµ°Å°Šé‹Æ—DæÌ×¸Þ
     , HF5.MST_FCµ°Å°Šé‹ÆCD
     , HF5.MST_FCµ°Å°Šé‹Æ–¼
     --¥¥¥ “X•Ü“`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[‡Œv‹àŠz                                                                                                                                             )      AS “X•Ü“`•[‹àŠz_“àÅž
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz, HF4.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz)                                                                                                   )      AS “X•Ü“`•[‹àŠz_”ñ‰ÛÅ‘ÎÛ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                                                         )      AS “X•Ü“`•[‹àŠz_ŠOÅ‘ÎÛ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_ŠOÅÁ”ïÅ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz)                                                                                                       )      AS “X•Ü“`•[‹àŠz_“àÅ‘ÎÛ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz)                                                                                                   )      AS “X•Ü“`•[‹àŠz_“àÅÁ”ïÅ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[‡Œv‹àŠz - ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz)                                                                            )      AS “X•Ü“`•[‹àŠz_Å”²
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz)                                                                      )      AS “X•Ü“`•[‹àŠz_Á”ïÅ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[‡Œv‹àŠz + HF5.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                )      AS “X•Ü“`•[‹àŠz_Åž
     --¤¤¤ •W€Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ)                                   )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)                               )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ)                                   )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)                               )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) - ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ))) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)                                                                                   )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ))) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Åž
     --¤¤¤ ŒyŒ¸Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                   )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                               )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                   )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                               )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) - ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ))) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                                                                   )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ))) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Åž
     --¤¤¤ ‹ŒÅ—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                               )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                             )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz, HF4.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz)                                                             )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz)                                                         )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[‡Œv‹àŠz - ISNULL(HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz, HF4.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz) - ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz)       )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + ISNULL(HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz, HF4.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz)                            )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“X•Ü“`•[‡Œv‹àŠz - ISNULL(HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz, HF4.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz) + HF5.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz     )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Åž
     --¥¥¥ “`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[‡Œv‹àŠz                                                                                                                                                 )      AS “`•[‹àŠz_“àÅž
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz, HF4.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz)                                                                                                           )      AS “`•[‹àŠz_”ñ‰ÛÅ‘ÎÛ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                                                             )      AS “`•[‹àŠz_ŠOÅ‘ÎÛ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                                           )      AS “`•[‹àŠz_ŠOÅÁ”ïÅ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz, HF4.“`•[“àÅ‘ÎÛ‹àŠz)                                                                                                               )      AS “`•[‹àŠz_“àÅ‘ÎÛ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz, HF4.“`•[“àÅÁ”ïÅ‹àŠz)                                                                                                           )      AS “`•[‹àŠz_“àÅÁ”ïÅ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[‡Œv‹àŠz - ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz, HF4.“`•[“àÅÁ”ïÅ‹àŠz)                                                                                        )      AS “`•[‹àŠz_Å”²
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[ŠOÅÁ”ïÅ‹àŠz + ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz, HF4.“`•[“àÅÁ”ïÅ‹àŠz)                                                                                  )      AS “`•[‹àŠz_Á”ïÅ
     , CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[‡Œv‹àŠz + HF5.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                        )      AS “`•[‹àŠz_Åž
     --¤¤¤ •W€Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ)                                           )) END AS “`•[‹àŠz_•W€Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)                                       )) END AS “`•[‹àŠz_•W€Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ)                                           )) END AS “`•[‹àŠz_•W€Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)                                       )) END AS “`•[‹àŠz_•W€Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) - ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)            )) END AS “`•[‹àŠz_•W€Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)                                                                                       )) END AS “`•[‹àŠz_•W€Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ, HF4.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ) + ISNULL(HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ, HF3.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)            )) END AS “`•[‹àŠz_•W€Å—¦_Åž
     --¤¤¤ ŒyŒ¸Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                           )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                       )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                           )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                       )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) - ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)            )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)                                                                                       )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF4.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) + ISNULL(HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ, HF3.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)            )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Åž
     --¤¤¤ ‹ŒÅ—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                   )) END AS “`•[‹àŠz_‹ŒÅ—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                 )) END AS “`•[‹àŠz_‹ŒÅ—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅ‘ÎÛ‹àŠz, HF4.“`•[“àÅ‘ÎÛ‹àŠz)                                                                     )) END AS “`•[‹àŠz_‹ŒÅ—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz, HF4.“`•[“àÅÁ”ïÅ‹àŠz)                                                                 )) END AS “`•[‹àŠz_‹ŒÅ—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[‡Œv‹àŠz - ISNULL(HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz, HF4.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz) - ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz, HF4.“`•[“àÅÁ”ïÅ‹àŠz)      )) END AS “`•[‹àŠz_‹ŒÅ—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[ŠOÅÁ”ïÅ‹àŠz + ISNULL(HF2.“`•[“àÅÁ”ïÅ‹àŠz, HF4.“`•[“àÅÁ”ïÅ‹àŠz)                                        )) END AS “`•[‹àŠz_‹ŒÅ—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF5.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF5.“`•[‡Œv‹àŠz - ISNULL(HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz, HF4.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz) + HF5.“`•[ŠOÅÁ”ïÅ‹àŠz                     )) END AS “`•[‹àŠz_‹ŒÅ—¦_Åž
  FROM J_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ HF5
  LEFT JOIN  S_“üo‰×—\’è“`•[HF HF1
    ON HF1.Šé‹ÆCD = HF5.Šé‹ÆCD
   AND HF1.Šé‹Æ“`•[”Ô† = HF5.Šé‹Æ“`•[”Ô†
   AND HF1.o‰×Šm’èÌ×¸Þ <> 1
  LEFT JOIN S_“üo‰×—\’è“`•[»ÌÞHF HF2
    ON HF1.Šé‹ÆCD = HF2.Šé‹ÆCD
   AND HF1.Šé‹Æ“`•[”Ô† = HF2.Šé‹Æ“`•[”Ô†
  LEFT JOIN  S_”„ã“`•[HF HF3
    ON HF5.Šé‹ÆCD = HF3.Šé‹ÆCD
   AND HF5.Šé‹Æ“`•[”Ô† = HF3.Šé‹Æ“`•[”Ô†
  LEFT JOIN S_”„ã“`•[»ÌÞHF HF4
    ON HF3.Šé‹ÆCD = HF4.Šé‹ÆCD
   AND HF3.Šé‹Æ“`•[”Ô† = HF4.Šé‹Æ“`•[”Ô†

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

