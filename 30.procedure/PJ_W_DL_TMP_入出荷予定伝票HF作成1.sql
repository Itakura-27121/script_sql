if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_W_DL_TMP_“üo‰×—\’è“`•[HFì¬1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_W_DL_TMP_“üo‰×—\’è“`•[HFì¬1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PJ_W_DL_TMP_“üo‰×—\’è“`•[HFì¬1
     @varAspitId                nvarchar(60)
    ,@varCreateDateTime         nvarchar(19)
    ,@numPatternCode            numeric(5,0)
    ,@numStartup                numeric(1,0)
    ,@numFTPShoriFlag           numeric(1, 0)
    ,@varDateColName            nvarchar(50)
    ,@varTargetDateFrom         varchar(10)
    ,@varTargetDateTo           varchar(10)
    ,@varTargetShimeTimeFrom    varchar(5)
    ,@varTargetShimeTimeTo      varchar(5)
    ,@varOutputBeginDate        varchar(10)
    ,@numShiiresakiCode         numeric(8, 0)
    ,@numExistsEigyosho         numeric(1, 0)
    ,@numExistsKigyo            numeric(1, 0)
    ,@numExistsTenpo            numeric(1, 0)
    ,@numExistsBumon            numeric(1, 0)
    ,@numExistsHaisouPattern    numeric(1, 0)
    ,@numShokuzaiCodeKubun      numeric(1, 0)
    ,@varShokuzaiCodeFrom       varchar(13)
    ,@varShokuzaiCodeTo         varchar(13)
    ,@numExistsShokuzaiCode     numeric(1, 0)
    ,@varShokuzaiName           varchar(50)
AS
BEGIN
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [PJ_W_DL_TMP_“üo‰×—\’è“`•[HFì¬1]
 *  ‹@”\ŠT—v    : TMP_“üo‰×—\’è“`•[HF‚Ìƒf[ƒ^‚ğW_DL_TMP_“üo‰×—\’è“`•[HF‚Ö“o˜^
 *  ˆø”        : @varAspitId               : AspitID
 *              : @varCreateDateTime        : ì¬“ú
 *              : @numPatternCode           : ÊßÀ°İCD
 *              : @numStartup               : ‹N“®ƒ^ƒCƒv
 *              : @numFTPShoriFlag          : ‘¦ó’Ç‰Á_FTPˆ—ƒtƒ‰ƒO
 *              : @varDateColName           : ‘ÎÛŠúŠÔ€–Ú–¼
 *              : @varTargetDateFrom        : ‘ÎÛŠúŠÔFrom
 *              : @varTargetDateTo          : ‘ÎÛŠúŠÔTo
 *              : @varShimeTimeFrom         : ’÷ŠÔFrom
 *              : @varShimeTimeTo           : ’÷ŠÔTo
 *              : @varOutputBeginDate       : o—Í‘ÎÛŠJn“ú
 *              : @numShiiresakiCode        : d“üæƒR[ƒhi‹N“®ƒ^ƒCƒv = 3 ‚Ìd“üæ’Šo‚É—˜—p@‹N“®ƒ^ƒCƒv <> 3 ‚Ì‚Æ‚«’l‚Í 0j
 *              : @numExistsEigyosho        : ‘I‘ğ‰c‹ÆŠ—L–³
 *              : @numExistsKigyo           : ‘I‘ğŠé‹Æ—L–³
 *              : @numExistsTenpo           : ‘I‘ğ“X•Ü—L–³
 *              : @numExistsBumon           : ‘I‘ğ•”–å—L–³
 *              : @numExistsHaisouPattern   : ‘I‘ğ”z‘—ÊßÀ°İ—L–³
 *              : @numShokuzaiCodeKubun     : HŞƒR[ƒhw’è‹æ•ª
 *              : @varShokuzaiCodeFrom      : HŞƒR[ƒhFrom
 *              : @varShokuzaiCodeTo        : HŞƒR[ƒhTo
 *              : @numExistsShokuzaiCode    : •¡”‘I‘ğHŞƒR[ƒh—L–³
 *              : @varShokuzaiName          : HŞ–¼
 *  –ß‚è’l      : ³íI—¹F0  ˆÙíI—¹F-1
 *  ”õl        : 
 *  XV—š—ğ    : Rev 18.2.27  No.17_069  ó’ƒf[ƒ^ƒ_ƒEƒ“ƒ[ƒh‚Ì‹@”\’Ç‰Á(s-743) V‹Kì¬ by ¼”ö
 *              : Rev 18.5.29  No.18_029 yƒEƒIƒNƒj—l‘Î‰ŠÜ‚Şzg—p“ú‘Î‰(s-856)ETHP300‚©‚çQÆ‚Å‚«‚é‚æ‚¤‚ÉC³E[‘—MæFAX”Ô†]A[“X•ÜFAX”Ô†]‚ğ’Ç‰Á by ‹g‘º
 *              : Rev 19.7.8   No.18_015 ŒyŒ¸Å—¦‘Î‰(s-57) - ‡Aó”­’ by —é–Ø
 *              : Rev 19.12.2  y•Ûç‘Î‰z ‘¦ó‚¯‚Å‚Qdó’‚·‚éihelp-4915j by ì‘º
 ************************************************************************/
    
    -- –‘Oíœ
    DELETE FROM [W_DL_TMP_“üo‰×—\’è“`•[HF]
    WHERE [AspitID] = @varAspitId
    AND [ì¬“ú] = @varCreateDateTime
    AND [ƒpƒ^[ƒ“CD] = @numPatternCode
    
    DECLARE @agstrQuery             NVARCHAR(MAX)   -- SQL•¶
    
    -- SQL\’z
    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_DL_TMP_“üo‰×—\’è“`•[HF] '
    SET @agstrQuery = @agstrQuery + '     ( ì¬“ú '
    SET @agstrQuery = @agstrQuery + '     , AspitID '
    SET @agstrQuery = @agstrQuery + '     , ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '     , Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '     , Šé‹Æ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , “X•ÜCD '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , •”–åCD '
    SET @agstrQuery = @agstrQuery + '     , •”–å–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , d“üæCD '
    SET @agstrQuery = @agstrQuery + '     , d“üæ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , d“üæ‰c‹ÆŠCD '
    SET @agstrQuery = @agstrQuery + '     , d“üæ‰c‹ÆŠ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‰È–ÚCD '
    SET @agstrQuery = @agstrQuery + '     , ‰È–Ú–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '     , Œ³Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '     , “`•[‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , x•¥‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , ”­’“ú '
    SET @agstrQuery = @agstrQuery + '     , d“ü“ú '
    SET @agstrQuery = @agstrQuery + '     , ¸Zd“ü“ú '
    SET @agstrQuery = @agstrQuery + '     , ”[•iæCD '
    SET @agstrQuery = @agstrQuery + '     , ”[•iæ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ”[•iæZŠ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , “`•[‹àŠz•„† '
	SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[‡Œv‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[‡Œv‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ”z‘—ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '     , ”z‘—ÊßÀ°İ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‘—MæFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '     , “X•ÜFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '     , •Ô•iŒ³”NŒ '
    SET @agstrQuery = @agstrQuery + '     , ‹ŒÅ—¦Ì×¸Ş '
    SET @agstrQuery = @agstrQuery + '     , Á”ïÅ—¦ '
    SET @agstrQuery = @agstrQuery + '     , Á”ïÅ—¦_ŒyŒ¸ '
    SET @agstrQuery = @agstrQuery + '     , XV“ú•t) '
    SET @agstrQuery = @agstrQuery + 'SELECT ''' + @varCreateDateTime + ''' AS ì¬“ú '
    SET @agstrQuery = @agstrQuery + '     , ''' + @varAspitId + ''' AS AspitID '
    SET @agstrQuery = @agstrQuery + '     , '   + CONVERT(varchar, @numPatternCode) + ' AS ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.Šé‹Æ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.“X•ÜCD '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.“X•Ü–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.•”–åCD '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.•”–å–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.d“üæCD '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.d“üæ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.d“üæ‰c‹ÆŠCD '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.‰c‹ÆŠ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.‰È–ÚCD '
    SET @agstrQuery = @agstrQuery + '     , M_‰È–Ú.‰È–Ú–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.Œ³Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.“`•[‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.x•¥‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.”­’“ú '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.d“ü“ú '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.¸Zd“ü“ú '
    SET @agstrQuery = @agstrQuery + '     , M_”[•iæ.”[•iæCD '
    SET @agstrQuery = @agstrQuery + '     , M_”[•iæ.”[•iæ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , M_”[•iæ.”[•iæZŠ '
	SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[‡Œv‹àŠz                    AS “X•Ü“`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz                AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ   AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ   AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz              AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[“àÅ‘ÎÛ‹àŠz                AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ   AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ   AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[“àÅÁ”ïÅ‹àŠz              AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz              AS “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[‡Œv‹àŠz                        AS “`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[ŠOÅ‘ÎÛ‹àŠz                    AS “`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ       AS “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ       AS “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[ŠOÅÁ”ïÅ‹àŠz                  AS “`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ     AS “`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ     AS “`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[“àÅ‘ÎÛ‹àŠz                    AS “`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ       AS “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ       AS “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[“àÅÁ”ïÅ‹àŠz                  AS “`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ     AS “`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ     AS “`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END * “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz                  AS “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.“X•Ü“`•[‡Œv‹àŠz >= 0 THEN CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN ''-'' ELSE '''' END ELSE CASE WHEN ‚g‚e.“`•[‹æ•ª = 1 THEN '''' ELSE ''-'' END END AS “`•[‹àŠz•„† '
	SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[‡Œv‹àŠz                   ) AS “X•Ü“`•[‡Œv‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz               ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ  ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ  ) AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz             ) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[“àÅ‘ÎÛ‹àŠz               ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ  ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ  ) AS “X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[“àÅÁ”ïÅ‹àŠz             ) AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ) AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ) AS “X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz             ) AS “X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[‡Œv‹àŠz                       ) AS “`•[‡Œv‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[ŠOÅ‘ÎÛ‹àŠz                   ) AS “`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ      ) AS “`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ      ) AS “`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[ŠOÅÁ”ïÅ‹àŠz                 ) AS “`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ    ) AS “`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ    ) AS “`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[“àÅ‘ÎÛ‹àŠz                   ) AS “`•[“àÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ      ) AS “`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ      ) AS “`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[“àÅÁ”ïÅ‹àŠz                 ) AS “`•[“àÅÁ”ïÅ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ    ) AS “`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ    ) AS “`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz                 ) AS “`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.”z‘—ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN ‚g‚e.”z‘—ÊßÀ°İCD = 0 THEN ''Šî–{”z‘—'' ELSE M_d“üæ”z‘—ÊßÀ°İ.”z‘—ÊßÀ°İ–¼Ì END AS ”z‘—ÊßÀ°İ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.‘—MæFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.“X•ÜFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.•Ô•iŒ³”NŒ '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.‹ŒÅ—¦Ì×¸Ş '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.Á”ïÅ—¦ '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.Á”ïÅ—¦_ŒyŒ¸ '
    SET @agstrQuery = @agstrQuery + '     , ‚g‚e.XV“ú•t '
    SET @agstrQuery = @agstrQuery + '  FROM (SELECT TMP_“üo‰×—\’è“`•[HF.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.Šé‹Æ–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•ÜCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.•”–åCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.•”–å–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.d“üæCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.d“üæ–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.d“üæ‰c‹ÆŠCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.‰c‹ÆŠ–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.‰È–ÚCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.Œ³Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.x•¥‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.”­’“ú '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.d“ü“ú '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.¸Zd“ü“ú '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü“`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.”z‘—ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.‘—MæFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•ÜFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.XV“ú•t '

    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.•Ô•iŒ³”NŒ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.‹ŒÅ—¦Ì×¸Ş '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '

    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.Á”ïÅ—¦_ŒyŒ¸ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[»ÌŞHF.Á”ïÅ—¦ '


    SET @agstrQuery = @agstrQuery + '          FROM TMP_“üo‰×—\’è“`•[HF '
    SET @agstrQuery = @agstrQuery + '          LEFT JOIN TMP_“üo‰×—\’è“`•[»ÌŞHF '
    SET @agstrQuery = @agstrQuery + '            ON TMP_“üo‰×—\’è“`•[»ÌŞHF.”­’“ú = TMP_“üo‰×—\’è“`•[HF.”­’“ú '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[»ÌŞHF.’÷ŠÔ = TMP_“üo‰×—\’è“`•[HF.’÷ŠÔ '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[»ÌŞHF.Šé‹ÆCD = TMP_“üo‰×—\’è“`•[HF.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[»ÌŞHF.Šé‹Æ“`•[”Ô† = TMP_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '         WHERE TMP_“üo‰×—\’è“`•[HF.' + @varDateColName + ' >= ''' + @varTargetDateFrom + ''' '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[HF.' + @varDateColName + ' <= ''' + @varTargetDateTo + ''' '
    IF @varTargetShimeTimeFrom <> ''
        SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[HF.’÷ŠÔ >= ''' + @varTargetShimeTimeFrom + ''' '
    IF @varTargetShimeTimeTo <> ''
        SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[HF.’÷ŠÔ <= ''' + @varTargetShimeTimeTo + ''' '
    SET @agstrQuery = @agstrQuery + '         UNION ALL '
    SET @agstrQuery = @agstrQuery + '        SELECT TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.Šé‹Æ–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•ÜCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.•”–åCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.•”–å–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.d“üæCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.d“üæ–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.d“üæ‰c‹ÆŠCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.‰c‹ÆŠ–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.‰È–ÚCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.Œ³Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.x•¥‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.”­’“ú '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.d“ü“ú '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.¸Zd“ü“ú '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü“`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[‡Œv‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[ŠOÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[ŠOÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.”z‘—ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.‘—MæFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•ÜFAX”Ô† '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.XV“ú•t '

    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.•Ô•iŒ³”NŒ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.‹ŒÅ—¦Ì×¸Ş '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '

    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.Á”ïÅ—¦_ŒyŒ¸ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“`•[“àÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.Á”ïÅ—¦ '

    SET @agstrQuery = @agstrQuery + '          FROM TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF '
    SET @agstrQuery = @agstrQuery + '          LEFT JOIN TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF '
    SET @agstrQuery = @agstrQuery + '            ON TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.SESSIONID = TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.SESSIONID '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.ì¬“ú = TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.ì¬“ú '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.»°ÊŞ°–¼ = TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.»°ÊŞ°–¼ '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.Šé‹ÆCD = TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰Á»ÌŞHF.Šé‹Æ“`•[”Ô† = TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '         WHERE TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.' + @varDateColName + ' >= ''' + @varTargetDateFrom + ''' '
    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.' + @varDateColName + ' <= ''' + @varTargetDateTo + ''' '
    BEGIN
        IF @numFTPShoriFlag = 0
		BEGIN
			SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.ì¬“ú < ''' + CONVERT(VARCHAR, GETDATE(), 111) + ' ' + @varTargetShimeTimeFrom + ':00'' '
            SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.FTPˆ—Ì×¸Ş = 0 '
		END
        ELSE
        BEGIN
            IF @numStartup = 2 OR @numStartup = 4
            BEGIN
                SET @agstrQuery = @agstrQuery + '           AND NOT EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM L_ó’ÃŞ°ÀDL’èŠúo—ÍŒ‹‰Ê WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE L_ó’ÃŞ°ÀDL’èŠúo—ÍŒ‹‰Ê.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
                SET @agstrQuery = @agstrQuery + '   AND L_ó’ÃŞ°ÀDL’èŠúo—ÍŒ‹‰Ê.ˆ—Œ‹‰Ê‹æ•ª IN (8, 9) '
                SET @agstrQuery = @agstrQuery + '   AND L_ó’ÃŞ°ÀDL’èŠúo—ÍŒ‹‰Ê.ˆ—I—¹“ú > TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.XV“ú•t) '
                SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.FTPˆ—Ì×¸Ş = 1 '
            END
            ELSE
            BEGIN
                IF @varTargetShimeTimeFrom <> ''
                    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.XV“ú•t >= REPLACE(CONVERT(varchar, ''' + @varTargetDateFrom + ' ' + @varTargetShimeTimeFrom + ':00'', 120), ''-'', ''/'') '
                IF @varTargetShimeTimeTo <> ''
                    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.XV“ú•t <= REPLACE(CONVERT(varchar, DATEADD(n, 30, ''' + @varTargetDateTo + ' ' + @varTargetShimeTimeTo + ':00''), 120), ''-'', ''/'') '
                IF @varTargetShimeTimeFrom <> '' OR @varTargetShimeTimeTo <> ''
                    SET @agstrQuery = @agstrQuery + '           AND TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁHF.FTPˆ—Ì×¸Ş = 1 '
            END
        END
    END
    SET @agstrQuery = @agstrQuery + '       ) AS ‚g‚e '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_‰È–Ú '
    SET @agstrQuery = @agstrQuery + '    ON M_‰È–Ú.Šé‹ÆCD = ‚g‚e.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '   AND M_‰È–Ú.‰È–ÚCD = ‚g‚e.‰È–ÚCD '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_”[•iæ•”–åŠÖ˜A•t‚¯ '
    SET @agstrQuery = @agstrQuery + '    ON M_”[•iæ•”–åŠÖ˜A•t‚¯.Šé‹ÆCD = ‚g‚e.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '   AND M_”[•iæ•”–åŠÖ˜A•t‚¯.“X•ÜCD = ‚g‚e.“X•ÜCD '
    SET @agstrQuery = @agstrQuery + '   AND M_”[•iæ•”–åŠÖ˜A•t‚¯.•”–åCD = ‚g‚e.•”–åCD '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_”[•iæ '
    SET @agstrQuery = @agstrQuery + '    ON M_”[•iæ.Šé‹ÆCD = M_”[•iæ•”–åŠÖ˜A•t‚¯.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '   AND M_”[•iæ.”[•iæCD = M_”[•iæ•”–åŠÖ˜A•t‚¯.”[•iæCD '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_d“üæ”z‘—ÊßÀ°İ '
    SET @agstrQuery = @agstrQuery + '    ON M_d“üæ”z‘—ÊßÀ°İ.Šé‹ÆCD = ‚g‚e.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '   AND M_d“üæ”z‘—ÊßÀ°İ.d“üæCD = ‚g‚e.d“üæCD '
    SET @agstrQuery = @agstrQuery + '   AND M_d“üæ”z‘—ÊßÀ°İ.”z‘—ÊßÀ°İCD = ‚g‚e.”z‘—ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + ' WHERE '
    BEGIN
        IF @numStartup = 1 OR @numStartup = 5   --‹N“®ƒ^ƒCƒv = 1 (‰æ–Ê‹N“®) or 5 (FTP—pƒf[ƒ^ì¬ƒoƒbƒ`‹N“®) ‚Ìê‡
        BEGIN
            --d“üæ
            SET @agstrQuery = @agstrQuery + 'EXISTS '
            SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğd“üæ WITH(NOLOCK) '
            SET @agstrQuery = @agstrQuery + ' WHERE WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğd“üæ.AspitID = ''' + @varAspitId + ''' '
            SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğd“üæ.ì¬“ú = ''' + @varCreateDateTime + ''' '
            SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğd“üæ.‘I‘ğd“üæCD = ‚g‚e.d“üæCD) '
            --•¡”‘I‘ğ€–Ú‚É‚æ‚éi‚è‚İ
            IF @numExistsEigyosho = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ.AspitID = ''' + @varAspitId + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ.ì¬“ú = ''' + @varCreateDateTime + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ.‘I‘ğd“üæCD = ‚g‚e.d“üæCD '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ.‘I‘ğ‰c‹ÆŠCD = ‚g‚e.d“üæ‰c‹ÆŠCD) '
            END
            IF @numExistsKigyo = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğŠé‹Æ WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğŠé‹Æ.AspitID = ''' + @varAspitId + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğŠé‹Æ.ì¬“ú = ''' + @varCreateDateTime + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğŠé‹Æ.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD) '
            END
            IF @numExistsTenpo = 1 AND @numStartup = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü.AspitID = ''' + @varAspitId + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü.ì¬“ú = ''' + @varCreateDateTime + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü.‘I‘ğ“X•ÜCD = ‚g‚e.“X•ÜCD) '
            END
            IF @numExistsBumon = 1 AND @numStartup = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.AspitID = ''' + @varAspitId + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.ì¬“ú = ''' + @varCreateDateTime + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.‘I‘ğ“X•ÜCD = ‚g‚e.“X•ÜCD '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.‘I‘ğ•”–åCD = ‚g‚e.•”–åCD) '
            END
            IF @numExistsHaisouPattern = 1 AND @numStartup = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.AspitID = ''' + @varAspitId + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.ì¬“ú = ''' + @varCreateDateTime + ''' '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.‘I‘ğd“üæCD = ‚g‚e.d“üæCD '
                SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.‘I‘ğ”z‘—ÊßÀ°İCD = ‚g‚e.”z‘—ÊßÀ°İCD) '
            END
        END
        ELSE                --‹N“®ƒ^ƒCƒv = 2 or 3 or 4 ‚Ìê‡
        BEGIN
            --d“üæ‚Ìi‚è‚İ
            BEGIN
                IF @numStartup = 3
                    SET @agstrQuery = @agstrQuery + '‚g‚e.d“üæCD = ' + CONVERT(varchar, @numShiiresakiCode) + ' '
                ELSE
                BEGIN
                    SET @agstrQuery = @agstrQuery + 'EXISTS '
                    SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğd“üæ WITH(NOLOCK) '
                    SET @agstrQuery = @agstrQuery + ' WHERE M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğd“üæ.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
                    SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğd“üæ.‘I‘ğd“üæCD = ‚g‚e.d“üæCD) '
                END
            END
            --•¡”‘I‘ğ€–Ú‚É‚æ‚éi‚è‚İ
            IF @numExistsEigyosho = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ.‘I‘ğd“üæCD = ‚g‚e.d“üæCD '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ‰c‹ÆŠ.‘I‘ğ‰c‹ÆŠCD = ‚g‚e.d“üæ‰c‹ÆŠCD) '
            END
            IF @numExistsKigyo = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğŠé‹Æ WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğŠé‹Æ.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğŠé‹Æ.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD) '
            END
            IF @numExistsTenpo = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ“X•Ü.‘I‘ğ“X•ÜCD = ‚g‚e.“X•ÜCD) '
            END
            IF @numExistsBumon = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.‘I‘ğ“X•ÜCD = ‚g‚e.“X•ÜCD '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ•”–å.‘I‘ğ•”–åCD = ‚g‚e.•”–åCD) '
            END
            IF @numExistsHaisouPattern = 1
            BEGIN
                SET @agstrQuery = @agstrQuery + 'AND EXISTS '
                SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ WITH(NOLOCK) '
                SET @agstrQuery = @agstrQuery + ' WHERE M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.‘I‘ğŠé‹ÆCD = ‚g‚e.Šé‹ÆCD '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.‘I‘ğd“üæCD = ‚g‚e.d“üæCD '
                SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_‘I‘ğ”z‘—ÊßÀ°İ.‘I‘ğ”z‘—ÊßÀ°İCD = ‚g‚e.”z‘—ÊßÀ°İCD) '
            END
        END
    END

    IF @numStartup = 4
        SET @agstrQuery = @agstrQuery + 'AND ‚g‚e.' + @varDateColName + ' >= ''' + @varOutputBeginDate + ''' '

    EXEC dbo.P_EXECSQL @agstrQuery, 'PJ_W_DL_TMP_“üo‰×—\’è“`•[HFì¬1'
    
    IF @@error = 0
    BEGIN
        RETURN 0
    END
    ELSE
    BEGIN
        RETURN -1
    END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
