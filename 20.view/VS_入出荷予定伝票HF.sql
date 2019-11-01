if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VS_“üo‰×—\’è“`•[HF]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VS_“üo‰×—\’è“`•[HF]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [VS_“üo‰×—\’è“`•[HF]
 *  ”õl        : ‹àŠz€–Ú‚Ì–½–¼‹K‘¥‚ÍˆÈ‰º‚Ì’Ê‚è
 *              :   á–{•”‹àŠzor“X•Ü‹àŠzâ_áÅ—¦â_á“à—eâ
 *  XV—š—ð    : Rev 19.7.30  No.18_015 ŒyŒ¸Å—¦‘Î‰ž(s-57) by —é–Ø
 ************************************************************************/

CREATE     VIEW VS_“üo‰×—\’è“`•[HF
AS

SELECT HF1.Šé‹ÆCD
     , HF1.Šé‹Æ“`•[”Ô†
     , HF1.Œ³Šé‹Æ“`•[”Ô†
     , HF1.Žd“üæ“`•[”Ô†
     , HF1.“X•ÜCD
     , HF1.•”–åCD
     , HF1.Žd“üæCD
     , HF1.Žd“üæ‰c‹ÆŠCD
     , HF1.‰È–ÚCD
     , HF1.”­’“ú
     , HF1.Žd“ü“ú
     , HF1.¸ŽZŽd“ü“ú
     , HF1.ŒŸ•i‹æ•ª
     , HF1.“`•[‹æ•ª
     , HF1.Žx•¥‹æ•ª
     , HF1.o‰×Šm’èÌ×¸Þ
     , HF1.o‰×C³Ì×¸Þ
     , HF1.ŒŸ•iÌ×¸Þ
     , HF1.–¾×Œ”
     , HF1.“`•[”­s‹æ•ª
     , HF1.ŒŸ•i“úŽž
     , HF1.XVÌ×¸Þ
     , HF1.“E—vÝ’è
     , HF1.•Ô•iŒ³”NŒŽ
     , HF1.‹ŒÅ—¦Ì×¸Þ
     , HF2.”z‘—ÊßÀ°ÝCD
     , HF2.Ëß¯·Ý¸Þ“ú
     , HF2.’Ç‰Á”z‘—‹æ•ª
     , HF2.Á”ïÅ—¦
     , HF2.Á”ïÅ—¦_ŒyŒ¸
     --¥¥¥ “X•Ü“`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz                                                                                                                                             )      AS “X•Ü“`•[‹àŠz_“àÅž
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_”ñ‰ÛÅ‘ÎÛ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                                                         )      AS “X•Ü“`•[‹àŠz_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz                                                                                                                                         )      AS “X•Ü“`•[‹àŠz_“àÅ‘ÎÛ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_“àÅÁ”ïÅ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                )      AS “X•Ü“`•[‹àŠz_Å”²
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                          )      AS “X•Ü“`•[‹àŠz_Á”ïÅ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                )      AS “X•Ü“`•[‹àŠz_Åž
     --¤¤¤ •W€Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                      )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Åž
     --¤¤¤ ŒyŒ¸Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                      )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Åž
     --¤¤¤ ‹ŒÅ—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                               )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                             )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz                                                                                               )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                             )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz - HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                         )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[‡Œv‹àŠz - HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                         )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Åž
     --¥¥¥ “`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[‡Œv‹àŠz                                                                                                                                                 )      AS “`•[‹àŠz_“àÅž
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz                                                                                                                                           )      AS “`•[‹àŠz_”ñ‰ÛÅ‘ÎÛ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                                                             )      AS “`•[‹àŠz_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                                           )      AS “`•[‹àŠz_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz                                                                                                                                             )      AS “`•[‹àŠz_“àÅ‘ÎÛ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                                           )      AS “`•[‹àŠz_“àÅÁ”ïÅ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[‡Œv‹àŠz - HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                        )      AS “`•[‹àŠz_Å”²
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                  )      AS “`•[‹àŠz_Á”ïÅ
     , CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[‡Œv‹àŠz + HF1.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                        )      AS “`•[‹àŠz_Åž
     --¤¤¤ •W€Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_•W€Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_•W€Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_•W€Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_•W€Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ - HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_•W€Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                              )) END AS “`•[‹àŠz_•W€Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_•W€Å—¦_Åž
     --¤¤¤ ŒyŒ¸Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ - HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                              )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Åž
     --¤¤¤ ‹ŒÅ—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                   )) END AS “`•[‹àŠz_‹ŒÅ—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                 )) END AS “`•[‹àŠz_‹ŒÅ—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz                                                                                                   )) END AS “`•[‹àŠz_‹ŒÅ—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                 )) END AS “`•[‹àŠz_‹ŒÅ—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[‡Œv‹àŠz - HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz - HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                     )) END AS “`•[‹àŠz_‹ŒÅ—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                        )) END AS “`•[‹àŠz_‹ŒÅ—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF1.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[‡Œv‹àŠz - HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz + HF1.“`•[ŠOÅÁ”ïÅ‹àŠz                                                     )) END AS “`•[‹àŠz_‹ŒÅ—¦_Åž
  FROM S_“üo‰×—\’è“`•[HF HF1
  LEFT JOIN S_“üo‰×—\’è“`•[»ÌÞHF HF2
    ON HF1.Šé‹ÆCD = HF2.Šé‹ÆCD
   AND HF1.Šé‹Æ“`•[”Ô† = HF2.Šé‹Æ“`•[”Ô†

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

