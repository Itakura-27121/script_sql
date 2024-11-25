if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_“üo‰×—\’è“`•[]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_“üo‰×—\’è“`•[]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_“üo‰×—\’è“`•[]
 *  ”õl        : VS_“üo‰×—\’è“`•[HF‚ðŽQl
 *  XV—š—ð    : Rev 24.11.14  V2A9-868 ”[•i–¾×‘‚Ì‰ü³“dŽq’ •ë•Û‘¶–@‘Î‰žis-1257j by ŽR‰º
 ************************************************************************/

CREATE     VIEW VJ_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_“üo‰×—\’è“`•[
AS

SELECT HF3.Šé‹ÆCD
     , HF3.Šé‹Æ“`•[”Ô†
     , HF1.Œ³Šé‹Æ“`•[”Ô†
     , HF1.Žd“üæ“`•[”Ô†
     , HF3.“X•ÜCD
     , HF3.•”–åCD
     , HF1.Žd“üæCD
     , HF3.‰c‹ÆŠCD
     , HF3.‰È–ÚCD
     , HF3.”­’“ú
     , HF3.”[•i“ú AS Žd“ü“ú
     , HF3.”„ã“ú AS ¸ŽZŽd“ü“ú
     , HF1.ŒŸ•i‹æ•ª
     , HF3.“`•[‹æ•ª
     , HF1.Žx•¥‹æ•ª
     , HF1.o‰×Šm’èÌ×¸Þ
     , HF1.o‰×C³Ì×¸Þ
     , HF1.ŒŸ•iÌ×¸Þ
     , HF1.–¾×Œ”
     , HF1.“`•[”­s‹æ•ª
     , HF1.ŒŸ•i“úŽž
     , HF1.XVÌ×¸Þ
     , HF1.“E—vÝ’è
     , HF3.•Ô•iŒ³”NŒŽ
     , HF1.‹ŒÅ—¦Ì×¸Þ
     , HF2.”z‘—ÊßÀ°ÝCD
     , HF2.Ëß¯·Ý¸Þ“ú
     , HF2.’Ç‰Á”z‘—‹æ•ª
     , HF3.Á”ïÅ—¦
     , HF3.Á”ïÅ—¦_ŒyŒ¸
     --¥¥¥ “X•Ü“`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[‡Œv‹àŠz                                                                                                                                             )      AS “X•Ü“`•[‹àŠz_“àÅž
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_”ñ‰ÛÅ‘ÎÛ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                                                         )      AS “X•Ü“`•[‹àŠz_ŠOÅ‘ÎÛ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_ŠOÅÁ”ïÅ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz                                                                                                                                         )      AS “X•Ü“`•[‹àŠz_“àÅ‘ÎÛ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                                       )      AS “X•Ü“`•[‹àŠz_“àÅÁ”ïÅ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[‡Œv‹àŠz - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                )      AS “X•Ü“`•[‹àŠz_Å”²
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                                          )      AS “X•Ü“`•[‹àŠz_Á”ïÅ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[‡Œv‹àŠz + HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                )      AS “X•Ü“`•[‹àŠz_Åž
     --¤¤¤ •W€Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                      )) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_•W€Å—¦_Åž
     --¤¤¤ ŒyŒ¸Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                  )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                      )) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ)) END AS “X•Ü“`•[‹àŠz_ŒyŒ¸Å—¦_Åž
     --¤¤¤ ‹ŒÅ—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                               )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                             )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz                                                                                               )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                                             )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[‡Œv‹àŠz - HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz - HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                         )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz                                                                )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“X•Ü“`•[‡Œv‹àŠz - HF2.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz + HF3.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz                                         )) END AS “X•Ü“`•[‹àŠz_‹ŒÅ—¦_Åž
     --¥¥¥ “`•[‹àŠzAÁ”ïÅ ¥¥¥
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[‡Œv‹àŠz                                                                                                                                                 )      AS “`•[‹àŠz_“àÅž
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz                                                                                                                                           )      AS “`•[‹àŠz_”ñ‰ÛÅ‘ÎÛ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                                                             )      AS “`•[‹àŠz_ŠOÅ‘ÎÛ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                                           )      AS “`•[‹àŠz_ŠOÅÁ”ïÅ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz                                                                                                                                             )      AS “`•[‹àŠz_“àÅ‘ÎÛ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                                           )      AS “`•[‹àŠz_“àÅÁ”ïÅ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[‡Œv‹àŠz - HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                        )      AS “`•[‹àŠz_Å”²
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                                  )      AS “`•[‹àŠz_Á”ïÅ
     , CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[‡Œv‹àŠz + HF3.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                                        )      AS “`•[‹àŠz_Åž
     --¤¤¤ •W€Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_•W€Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_•W€Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_•W€Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_•W€Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ - HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_•W€Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ                                              )) END AS “`•[‹àŠz_•W€Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ + HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_•W€Å—¦_Åž
     --¤¤¤ ŒyŒ¸Å—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                      )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                                                                    )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ - HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ                                              )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 1 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF1.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF2.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ + HF1.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ            )) END AS “`•[‹àŠz_ŒyŒ¸Å—¦_Åž
     --¤¤¤ ‹ŒÅ—¦•ª ¤¤¤
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[ŠOÅ‘ÎÛ‹àŠz                                                                                                   )) END AS “`•[‹àŠz_‹ŒÅ—¦_ŠOÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[ŠOÅÁ”ïÅ‹àŠz                                                                                                 )) END AS “`•[‹àŠz_‹ŒÅ—¦_ŠOÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅ‘ÎÛ‹àŠz                                                                                                   )) END AS “`•[‹àŠz_‹ŒÅ—¦_“àÅ‘ÎÛ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                                                 )) END AS “`•[‹àŠz_‹ŒÅ—¦_“àÅÁ”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[‡Œv‹àŠz - HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz - HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                     )) END AS “`•[‹àŠz_‹ŒÅ—¦_Å”²
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[ŠOÅÁ”ïÅ‹àŠz + HF2.“`•[“àÅÁ”ïÅ‹àŠz                                                                        )) END AS “`•[‹àŠz_‹ŒÅ—¦_Á”ïÅ
     , CASE WHEN HF1.‹ŒÅ—¦Ì×¸Þ = 0 THEN 0 ELSE (CASE WHEN HF3.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * (HF3.“`•[‡Œv‹àŠz - HF2.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz + HF3.“`•[ŠOÅÁ”ïÅ‹àŠz                                                     )) END AS “`•[‹àŠz_‹ŒÅ—¦_Åž
  FROM S_“üo‰×—\’è“`•[HF HF1
  LEFT JOIN S_“üo‰×—\’è“`•[»ÌÞHF HF2
    ON HF1.Šé‹ÆCD = HF2.Šé‹ÆCD
   AND HF1.Šé‹Æ“`•[”Ô† = HF2.Šé‹Æ“`•[”Ô†
  INNER JOIN J_“dŽq’ •ëƒf[ƒ^HF_”[•i–¾×‘_Žd“üæ HF3
    ON HF1.Šé‹ÆCD = HF3.Šé‹ÆCD
   AND HF1.Šé‹Æ“`•[”Ô† = HF3.Šé‹Æ“`•[”Ô†

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

