if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_W_DL_TMP_“üo‰×—\’è“`•[MFì¬1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_W_DL_TMP_“üo‰×—\’è“`•[MFì¬1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PJ_W_DL_TMP_“üo‰×—\’è“`•[MFì¬1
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
 *  ƒIƒuƒWƒFƒNƒg: [PJ_W_DL_TMP_“üo‰×—\’è“`•[MFì¬1]
 *  ‹@”\ŠT—v    : TMP_“üo‰×—\’è“`•[MF‚Ìƒf[ƒ^‚ğW_DL_TMP_“üo‰×—\’è“`•[MF‚Ö“o˜^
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
 *              : Rev 18.5.29  No.18_029 yƒEƒIƒNƒj—l‘Î‰ŠÜ‚Şzg—p“ú‘Î‰(s-856)E[“E—vCD]A[“E—v•¶Œ¾]‚ğ’Ç‰Á by ‹g‘º
 *              : Rev 19.7.8   No.18_015 ŒyŒ¸Å—¦‘Î‰(s-57) - ‡Aó”­’ by —é–Ø
 ************************************************************************/
    
    -- –‘Oíœ
    DELETE FROM [W_DL_TMP_“üo‰×—\’è“`•[MF]
    WHERE [AspitID] = @varAspitId
    AND [ì¬“ú] = @varCreateDateTime
    AND [ƒpƒ^[ƒ“CD] = @numPatternCode
    

    DECLARE @agstrQuery             NVARCHAR(MAX)   -- SQL•¶
    
    -- SQL\’z
    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_DL_TMP_“üo‰×—\’è“`•[MF] '
    SET @agstrQuery = @agstrQuery + '     ( ì¬“ú '
    SET @agstrQuery = @agstrQuery + '     , AspitID '
    SET @agstrQuery = @agstrQuery + '     , ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '     , Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '     , Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '     , s”Ô† '
    SET @agstrQuery = @agstrQuery + '     , Šé‹ÆHŞCD '
    SET @agstrQuery = @agstrQuery + '     , Šé‹ÆHŞ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ‹ÆÒCD '
    SET @agstrQuery = @agstrQuery + '     , ‹KŠi '
    SET @agstrQuery = @agstrQuery + '     , ‹ÆÒHŞCD '
    SET @agstrQuery = @agstrQuery + '     , ‹ÆÒHŞ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ’P‰¿’PˆÊ '
    SET @agstrQuery = @agstrQuery + '     , ”­’’PˆÊ '
    SET @agstrQuery = @agstrQuery + '     , “X•Üd“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , d“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , ”­’“ü” '
    SET @agstrQuery = @agstrQuery + '     , ”­’”—Ê '
    SET @agstrQuery = @agstrQuery + '     , ”­’”—Ê_“ü”l—¶ '
    SET @agstrQuery = @agstrQuery + '     , d“ü”—Ê '
    SET @agstrQuery = @agstrQuery + '     , “X•Üd“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , d“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , d“ü”—Ê•„† '
    SET @agstrQuery = @agstrQuery + '     , d“ü”—Ê_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “X•Üd“ü‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , d“ü‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , “E—vCD '
    SET @agstrQuery = @agstrQuery + '     , “E—v•¶Œ¾ '
    SET @agstrQuery = @agstrQuery + '     , Á”ïÅ‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , Á”ïÅ—¦‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , Å”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , “X•ÜÅ”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , ’P‰¿Á”ïÅ '
    SET @agstrQuery = @agstrQuery + '     , “X•Ü’P‰¿Á”ïÅ '
    SET @agstrQuery = @agstrQuery + '     ) '
    SET @agstrQuery = @agstrQuery + 'SELECT ''' + @varCreateDateTime + ''' AS ì¬“ú '
    SET @agstrQuery = @agstrQuery + '     , ''' + @varAspitId + '''AS AspitID '
    SET @agstrQuery = @agstrQuery + '     , '   + CONVERT(varchar, @numPatternCode) + ' AS ÊßÀ°İCD '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.s”Ô† '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.Šé‹ÆHŞCD '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.Šé‹ÆHŞ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , M_‹ÆÒŠé‹ÆHŞ.‹ÆÒCD '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.‹KŠi '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.‹ÆÒHŞCD '
    SET @agstrQuery = @agstrQuery + '     , M_‹ÆÒŠé‹ÆHŞ.‹ÆÒHŞ–¼Ì '
    SET @agstrQuery = @agstrQuery + '     , ’P‰¿’PˆÊ.’PˆÊ–¼Ì AS ’P‰¿’PˆÊ '
    SET @agstrQuery = @agstrQuery + '     , ”­’’PˆÊ.’PˆÊ–¼Ì AS ”­’’PˆÊ '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.“X•Üd“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.d“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.”­’“ü” '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.”­’”—Ê '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.”­’”—Ê * ‚l‚e.”­’“ü” AS ”­’”—Ê_“ü”l—¶ '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -‚l‚e.d“ü”—Ê ELSE ‚l‚e.d“ü”—Ê END AS d“ü”—Ê '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -‚l‚e.“X•Üd“ü‹àŠz ELSE ‚l‚e.“X•Üd“ü‹àŠz END AS “X•Üd“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -‚l‚e.d“ü‹àŠz ELSE ‚l‚e.d“ü‹àŠz END AS d“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN CASE WHEN ‚l‚e.d“ü”—Ê >= 0 THEN ''-'' ELSE '''' END ELSE CASE WHEN ‚l‚e.d“ü”—Ê >= 0 THEN '''' ELSE ''-'' END END AS d“ü”—Ê•„† '
    SET @agstrQuery = @agstrQuery + '     , ABS(‚l‚e.d“ü”—Ê) AS d“ü”—Ê_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(‚l‚e.“X•Üd“ü‹àŠz) AS “X•Üd“ü‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ABS(‚l‚e.d“ü‹àŠz) AS d“ü‹àŠz_•„†–³ '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.“E—vCD'
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.“E—v•¶Œ¾'
	SET @agstrQuery = @agstrQuery + '     , ‚l‚e.Á”ïÅ‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.Á”ïÅ—¦‹æ•ª '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.Å”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.“X•ÜÅ”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.’P‰¿Á”ïÅ '
    SET @agstrQuery = @agstrQuery + '     , ‚l‚e.“X•Ü’P‰¿Á”ïÅ '

    SET @agstrQuery = @agstrQuery + '  FROM W_DL_TMP_“üo‰×—\’è“`•[HF '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN '
    SET @agstrQuery = @agstrQuery + '       (SELECT Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '             , Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '             , s”Ô† '
    SET @agstrQuery = @agstrQuery + '             , Šé‹ÆHŞCD '
    SET @agstrQuery = @agstrQuery + '             , Šé‹ÆHŞ–¼Ì'
    SET @agstrQuery = @agstrQuery + '             , ‹KŠi '
    SET @agstrQuery = @agstrQuery + '             , ‹ÆÒHŞCD '
    SET @agstrQuery = @agstrQuery + '             , “X•Üd“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , d“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , ”­’“ü” '
    SET @agstrQuery = @agstrQuery + '             , ”­’”—Ê '
    SET @agstrQuery = @agstrQuery + '             , ”­’’PˆÊ '
    SET @agstrQuery = @agstrQuery + '             , d“ü”—Ê '
    SET @agstrQuery = @agstrQuery + '             , ’P‰¿’PˆÊ '
    SET @agstrQuery = @agstrQuery + '             , “X•Üd“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , d“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , “E—vCD '
    SET @agstrQuery = @agstrQuery + '             , “E—v•¶Œ¾ '
    SET @agstrQuery = @agstrQuery + '             , Á”ïÅ‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , Á”ïÅ—¦‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , Å”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , “X•ÜÅ”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , ’P‰¿Á”ïÅ '
    SET @agstrQuery = @agstrQuery + '             , “X•Ü’P‰¿Á”ïÅ '
    SET @agstrQuery = @agstrQuery + '          FROM TMP_“üo‰×—\’è“`•[MF '
    SET @agstrQuery = @agstrQuery + '         UNION ALL'
    SET @agstrQuery = @agstrQuery + '        SELECT Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '             , Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '             , s”Ô† '
    SET @agstrQuery = @agstrQuery + '             , Šé‹ÆHŞCD '
    SET @agstrQuery = @agstrQuery + '             , Šé‹ÆHŞ–¼Ì '
    SET @agstrQuery = @agstrQuery + '             , ‹KŠi '
    SET @agstrQuery = @agstrQuery + '             , ‹ÆÒHŞCD '
    SET @agstrQuery = @agstrQuery + '             , “X•Üd“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , d“ü’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , ”­’“ü” '
    SET @agstrQuery = @agstrQuery + '             , ”­’”—Ê '
    SET @agstrQuery = @agstrQuery + '             , ”­’’PˆÊ '
    SET @agstrQuery = @agstrQuery + '             , d“ü”—Ê '
    SET @agstrQuery = @agstrQuery + '             , ’P‰¿’PˆÊ '
    SET @agstrQuery = @agstrQuery + '             , “X•Üd“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , d“ü‹àŠz '
    SET @agstrQuery = @agstrQuery + '             , “E—vCD '
    SET @agstrQuery = @agstrQuery + '             , “E—v•¶Œ¾ '
    SET @agstrQuery = @agstrQuery + '             , Á”ïÅ‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , Á”ïÅ—¦‹æ•ª '
    SET @agstrQuery = @agstrQuery + '             , Å”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , “X•ÜÅ”²’P‰¿ '
    SET @agstrQuery = @agstrQuery + '             , ’P‰¿Á”ïÅ '
    SET @agstrQuery = @agstrQuery + '             , “X•Ü’P‰¿Á”ïÅ '
    SET @agstrQuery = @agstrQuery + '          FROM TMP_“üo‰×—\’è“`•[_‘¦ó’Ç‰ÁMF '
    SET @agstrQuery = @agstrQuery + '       ) AS ‚l‚e '
    SET @agstrQuery = @agstrQuery + '    ON ‚l‚e.Šé‹ÆCD = W_DL_TMP_“üo‰×—\’è“`•[HF.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '   AND ‚l‚e.Šé‹Æ“`•[”Ô† = W_DL_TMP_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô† '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_‹ÆÒŠé‹ÆHŞ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON M_‹ÆÒŠé‹ÆHŞ.Šé‹ÆCD = ‚l‚e.Šé‹ÆCD '
    SET @agstrQuery = @agstrQuery + '   AND M_‹ÆÒŠé‹ÆHŞ.‹ÆÒCD = W_DL_TMP_“üo‰×—\’è“`•[HF.d“üæCD '
    SET @agstrQuery = @agstrQuery + '   AND M_‹ÆÒŠé‹ÆHŞ.‹ÆÒHŞCD = ‚l‚e.‹ÆÒHŞCD '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_’PˆÊ AS ’P‰¿’PˆÊ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON ’P‰¿’PˆÊ.’PˆÊCD = ‚l‚e.’P‰¿’PˆÊ '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_’PˆÊ AS ”­’’PˆÊ  WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON ”­’’PˆÊ.’PˆÊCD = ‚l‚e.”­’’PˆÊ '
    SET @agstrQuery = @agstrQuery + ' WHERE W_DL_TMP_“üo‰×—\’è“`•[HF.ì¬“ú = ''' + @varCreateDateTime + ''' '
    SET @agstrQuery = @agstrQuery + '   AND W_DL_TMP_“üo‰×—\’è“`•[HF.AspitID = ''' + @varAspitId + ''' '
    SET @agstrQuery = @agstrQuery + '   AND W_DL_TMP_“üo‰×—\’è“`•[HF.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
    --HŞCD‚É‚æ‚éi‚è‚İ
    IF @numShokuzaiCodeKubun = 1 --’lw’è
        IF @varShokuzaiCodeFrom <> ''
            SET @agstrQuery = @agstrQuery + 'AND ‚l‚e.‹ÆÒHŞCD = ''' + @varShokuzaiCodeFrom + ''' '
    IF @numShokuzaiCodeKubun = 3 --‘O•ûˆê’v
        IF @varShokuzaiCodeFrom <> ''
            SET @agstrQuery = @agstrQuery + 'AND ‚l‚e.‹ÆÒHŞCD LIKE ''' + @varShokuzaiCodeFrom + '%'' '
    IF @numShokuzaiCodeKubun = 4 --”ÍˆÍw’è
    BEGIN
        IF @varShokuzaiCodeFrom <> ''
            SET @agstrQuery = @agstrQuery + 'AND ‚l‚e.‹ÆÒHŞCD >= ''' + @varShokuzaiCodeFrom + ''' '
        IF @varShokuzaiCodeTo <> ''
            SET @agstrQuery = @agstrQuery + 'AND ‚l‚e.‹ÆÒHŞCD <= ''' + @varShokuzaiCodeTo + ''' '
    END
    IF @numShokuzaiCodeKubun = 2 AND @numExistsShokuzaiCode = 1 --•¡”w’è ‚©‚Â “ü—ÍƒR[ƒh—L‚è
    BEGIN
        IF @numStartup = 1  --‰æ–Ê‹N“®
        BEGIN
            SET @agstrQuery = @agstrQuery + 'AND EXISTS '
            SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_•¡”‘I‘ğHŞƒR[ƒh WITH(NOLOCK) '
            SET @agstrQuery = @agstrQuery + ' WHERE WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_•¡”‘I‘ğHŞº°ÄŞ.AspitID = ''' + @varAspitId + ''' '
            SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_•¡”‘I‘ğHŞº°ÄŞ.ì¬“ú = ''' + @varCreateDateTime + ''' '
            SET @agstrQuery = @agstrQuery + ' AND WJ_ó’ÃŞ°ÀDL_ŒŸõğŒ_•¡”‘I‘ğHŞº°ÄŞ.‹ÆÒHŞCD = ‚l‚e.‹ÆÒHŞCD) '
        END
        ELSE                --‹N“®ƒ^ƒCƒv = 2 or 3 or 4 ‚Ìê‡
        BEGIN
            SET @agstrQuery = @agstrQuery + 'AND EXISTS '
            SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_ó’ÃŞ°ÀDL_ŒŸõğŒ_•¡”‘I‘ğHŞº°ÄŞ WITH(NOLOCK) '
            SET @agstrQuery = @agstrQuery + ' WHERE M_ó’ÃŞ°ÀDL_ŒŸõğŒ_•¡”‘I‘ğHŞº°ÄŞ.ÊßÀ°İCD = ' + CONVERT(varchar, @numPatternCode) + ' '
            SET @agstrQuery = @agstrQuery + ' AND M_ó’ÃŞ°ÀDL_ŒŸõğŒ_•¡”‘I‘ğHŞº°ÄŞ.‹ÆÒHŞCD = ‚l‚e.‹ÆÒHŞCD) '
        END
    END
    --HŞ–¼Ì‚É‚æ‚éi‚è‚İ
    IF @varShokuzaiName <> ''
        SET @agstrQuery = @agstrQuery + 'AND M_‹ÆÒŠé‹ÆHŞ.‹ÆÒHŞ–¼Ì LIKE ''%' + @varShokuzaiName + '%'' '

    EXEC dbo.P_EXECSQL @agstrQuery, 'PJ_W_DL_TMP_“üo‰×—\’è“`•[MFì¬1'
    
    IF @@error = 0
    BEGIN
	    --[TMP_“üo‰×—\’è“`•[»ÌŞMF]ŠÖ˜A€–Ú‚ÌXV
        UPDATE [W_DL_TMP_“üo‰×—\’è“`•[MF] SET
         [”­’‘Œ“”[•i‘”Ô†] = TMP.”­’‘Œ“”[•i‘”Ô†
        ,[À{“ú] = TMP.À{“ú
        ,[Hí–¼] = TMP.Hí–¼
        ,[’ñ‹ŸŠÔCD] = TMP.’ñ‹ŸŠÔCD
        ,[’ñ‹ŸŠÔ–¼Ì] = TMP.’ñ‹ŸŠÔ–¼Ì
        ,[—¿—–¼] = TMP.—¿—–¼
        ,[”­’Ò] = TMP.”­’Ò
        ,[Ó”CÒ] = TMP.Ó”CÒ
         FROM 
        (SELECT
         ‚l‚e.[ì¬“ú]
        ,‚l‚e.[AspitID]
        ,‚l‚e.[ÊßÀ°İCD]
        ,‚l‚e.[Šé‹ÆCD]
        ,‚l‚e.[Šé‹Æ“`•[”Ô†]
        ,‚l‚e.[s”Ô†]
        ,»ÌŞ‚l‚e.[”­’‘Œ“”[•i‘”Ô†]
        ,»ÌŞ‚l‚e.[À{“ú]
        ,»ÌŞ‚l‚e.[Hí–¼]
        ,»ÌŞ‚l‚e.[’ñ‹ŸŠÔCD]
        ,[MNT_’ñ‹ŸŠÔ].[’ñ‹ŸŠÔ–¼Ì]
        ,»ÌŞ‚l‚e.[—¿—–¼]
        ,»ÌŞ‚l‚e.[”­’Ò]
        ,»ÌŞ‚l‚e.[Ó”CÒ]
         FROM [W_DL_TMP_“üo‰×—\’è“`•[MF] AS ‚l‚e WITH(NOLOCK)
         LEFT JOIN [TMP_“üo‰×—\’è“`•[»ÌŞMF]
           AS »ÌŞ‚l‚e
           ON »ÌŞ‚l‚e.[Šé‹ÆCD] = ‚l‚e.[Šé‹ÆCD]
          AND »ÌŞ‚l‚e.[Šé‹Æ“`•[”Ô†] = ‚l‚e.[Šé‹Æ“`•[”Ô†]
          AND »ÌŞ‚l‚e.[s”Ô†] = ‚l‚e.[s”Ô†]
         LEFT JOIN [MNT_’ñ‹ŸŠÔ] WITH(NOLOCK)
           ON [MNT_’ñ‹ŸŠÔ].[Šé‹ÆCD] = ‚l‚e.[Šé‹ÆCD]
          AND [MNT_’ñ‹ŸŠÔ].[’ñ‹ŸŠÔCD] = »ÌŞ‚l‚e.[’ñ‹ŸŠÔCD]
         WHERE ‚l‚e.[ì¬“ú] = @varCreateDateTime
           AND ‚l‚e.[AspitID] = @varAspitId
           AND ‚l‚e.[ÊßÀ°İCD] = @numPatternCode
        ) AS TMP
         WHERE [W_DL_TMP_“üo‰×—\’è“`•[MF].[ì¬“ú] = TMP.[ì¬“ú]
           AND [W_DL_TMP_“üo‰×—\’è“`•[MF].[AspitID] = TMP.[AspitID]
           AND [W_DL_TMP_“üo‰×—\’è“`•[MF].[ÊßÀ°İCD] = TMP.[ÊßÀ°İCD]
           AND [W_DL_TMP_“üo‰×—\’è“`•[MF].[Šé‹ÆCD] = TMP.[Šé‹ÆCD]
           AND [W_DL_TMP_“üo‰×—\’è“`•[MF].[Šé‹Æ“`•[”Ô†] = TMP.[Šé‹Æ“`•[”Ô†]
           AND [W_DL_TMP_“üo‰×—\’è“`•[MF].[s”Ô†] = TMP.[s”Ô†]
        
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
