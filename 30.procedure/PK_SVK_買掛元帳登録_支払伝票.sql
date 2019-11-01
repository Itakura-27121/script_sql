if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_SVK_”ƒŠ|Œ³’ “o˜^_x•¥“`•[]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_SVK_”ƒŠ|Œ³’ “o˜^_x•¥“`•[]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PK_SVK_”ƒŠ|Œ³’ “o˜^_x•¥“`•[
	 @varSessionID varchar(20)					/* ¾¯¼®İID */
	,@varCreateDateTime varchar(19)				/* ì¬“ú */
	,@varServerName varchar(20)					/* »°ÊŞ°–¼ */
	,@numKensakuJikkoUserKigyoCode numeric(8,0)	/* ŒŸõÀsÕ°»ŞŠé‹ÆCD */
	,@numKensakuJikkoUserTenpoCode numeric(4,0)	/* ŒŸõÀsÕ°»Ş“X•ÜCD */
	,@varKensakuJikkoUserId varchar(8)			/* ŒŸõÀsÕ°»ŞID */
	,@varShiireDateFrom varchar(10)				/* d“ü“úFrom */
	,@varShiireDateTo varchar(10)				/* d“ü“úTo */
	,@numOutputTanni numeric(1,0)				/* o—Í’PˆÊ */
	,@numKamoku numeric(1,0)					/* ‰È–Ú */
	,@numBumon numeric(1,0)						/* •”–å */
	,@numGyotai numeric(1,0)					/* ‹Æ‘Ô */
	,@numChiku numeric(1,0)						/* ’n‹æ */
	,@numKingakuDispKubun numeric(1,0)			/* ‹àŠz•\¦‹æ•ª */
	,@numChohyoSetting_FormatPage numeric(1,0)	/* ’ •[İ’è_ƒy[ƒW”Ô† */
	,@numChohyoSetting_FormatDate numeric(1,0)	/* ’ •[İ’è_o—Í“ú•t */
	,@numChohyoSetting_FormatTime numeric(1,0)	/* ’ •[İ’è_o—ÍŠÔ */
	,@numIsExistsSentakuShiiresaki numeric(1,0)	/* d“üæ‘I‘ğÌ×¸Ş */
	,@numIsExistsSentakuTenpo numeric(1,0)		/* “X•Ü‘I‘ğÌ×¸Ş */
	,@numIsExistsSentakuChiku numeric(1,0)		/* ’n‹æ‘I‘ğÌ×¸Ş */
	,@numIsExistsSentakuGyotai numeric(1,0)		/* ‹Æ‘Ô‘I‘ğÌ×¸Ş */
AS
BEGIN

/************************************************************************
 *	ƒIƒuƒWƒFƒNƒg: ƒXƒgƒAƒhƒvƒƒV[ƒWƒƒ
 *	ŠÖ”–¼		: dbo.PK_SVK_”ƒŠ|Œ³’ “o˜^_x•¥“`•[
 *	‹@”\ŠT—v	: ”ƒŠ|Œ³’ ƒvƒŒƒrƒ…[—p‚Ì“o˜^ƒvƒƒV[ƒWƒƒ[x•¥“`•[“o˜^]
 *	ˆø”		: varSessionID						: ƒZƒbƒVƒ‡ƒ“ID
 *				: varCreateDateTime					: ì¬“ú
 *				: varServerName						: »°ÊŞ°–¼
 *				: numKensakuJikkoUserKigyoCode		: ŒŸõÀsÕ°»ŞŠé‹ÆCD
 *				: numKensakuJikkoUserTenpoCode		: ŒŸõÀsÕ°»Ş“X•ÜCD
 *				: varKensakuJikkoUserId 			: ŒŸõÀsÕ°»ŞID
 *				: varShiireDateFrom 				: d“ü“úFrom
 *				: varShiireDateTo 					: d“ü“úTo
 *				: numOutputTanni 					: o—Í’PˆÊ
 *				: numKamoku 						: ‰È–Ú
 *				: numBumon 							: •”–å
 *				: numGyotai 						: ‹Æ‘Ô
 *				: numChiku 							: ’n‹æ
 *				: numKingakuDispKubun 				: ‹àŠz•\¦‹æ•ª
 *				: numChohyoSetting_FormatPage 		: ’ •[İ’è_ƒy[ƒW”Ô†
 *				: numChohyoSetting_FormatDate 		: ’ •[İ’è_o—Í“ú•t
 *				: numChohyoSetting_FormatTime 		: ’ •[İ’è_o—ÍŠÔ
 *				: numIsExistsSentakuShiiresaki		: d“üæ‘I‘ğÌ×¸Ş
 *				: numIsExistsSentakuTenpo 			: “X•Ü‘I‘ğÌ×¸Ş
 *				: numIsExistsSentakuChiku 			: ’n‹æ‘I‘ğÌ×¸Ş
 *				: numIsExistsSentakuGyotai			: ‹Æ‘Ô‘I‘ğÌ×¸Ş
 *	–ß’l		: 0(¬Œ÷) or ´×°º°ÄŞ
 *	”õl		: 
 *	XV—š—ğ	: Rev 16.6.10 V‹Kì¬ by “¡–{.
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL•¶

    /* **************************************** */
    /* *******[W_PV_K_x•¥“`•[HF]‚Ö“o˜^ ******* */
    /* **************************************** */
	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_PV_K_x•¥“`•[HF] ('
	SET @agstrQuery = @agstrQuery + '  SESSIONID'
	SET @agstrQuery = @agstrQuery + '  , [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , [Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + '  , [“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [d“üæCD]'
	SET @agstrQuery = @agstrQuery + '  , [x•¥“ú]'
	SET @agstrQuery = @agstrQuery + '  , [“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [Õ°»ŞID]'
	SET @agstrQuery = @agstrQuery + '  , [XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ' )'
	SET @agstrQuery = @agstrQuery + ' SELECT '
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , [K_x•¥“`•[HF].[Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + '  , [K_x•¥“`•[HF].[“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [K_x•¥“`•[HF].[d“üæCD]'
	SET @agstrQuery = @agstrQuery + '  , [K_x•¥“`•[HF].[x•¥“ú]'
	SET @agstrQuery = @agstrQuery + '  , [K_x•¥“`•[HF].[“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [K_x•¥“`•[HF].[Õ°»ŞID]'
	SET @agstrQuery = @agstrQuery + '  , [K_x•¥“`•[HF].[XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ' FROM K_x•¥“`•[HF'
	SET @agstrQuery = @agstrQuery + ' WHERE '
	SET @agstrQuery = @agstrQuery + '      K_x•¥“`•[HF.Šé‹ÆCD = ' + CONVERT(varchar,@numKensakuJikkoUserKigyoCode)
	SET @agstrQuery = @agstrQuery + '  AND K_x•¥“`•[HF.x•¥“ú BETWEEN ''' + @varShiireDateFrom + ''' AND ''' + @varShiireDateTo + ''''

    If @numIsExistsSentakuShiiresaki = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ.[‘I‘ğŠé‹ÆCD]    = K_x•¥“`•[HF.Šé‹ÆCD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ.[‘I‘ğd“üæCD]  = K_x•¥“`•[HF.d“üæCD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End

	-- SQLÀs
	EXEC(@agstrQuery)
	IF @@error <> 0 GOTO ErrorProc
	
    /* **************************************** */
    /* *******[W_PV_K_x•¥“`•[MF]‚Ö“o˜^ ******* */
    /* **************************************** */
	IF @numOutputTanni = 1
    --o—Í’PˆÊ‚ª“`•[–¾×’PˆÊ‚Ìê‡
    BEGIN
		SET @agstrQuery = ''
		SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_PV_K_x•¥“`•[MF] ('
		SET @agstrQuery = @agstrQuery + '  SESSIONID'
		SET @agstrQuery = @agstrQuery + '  , [ì¬“ú]'
		SET @agstrQuery = @agstrQuery + '  , [ƒT[ƒo[–¼]'
		SET @agstrQuery = @agstrQuery + '  , [Šé‹ÆCD]'
		SET @agstrQuery = @agstrQuery + '  , [“`•[”Ô†]'
		SET @agstrQuery = @agstrQuery + '  , [s”Ô†]'
		SET @agstrQuery = @agstrQuery + '  , [x•¥•û–@]'
		SET @agstrQuery = @agstrQuery + '  , [x•¥‹àŠz]'
		SET @agstrQuery = @agstrQuery + '  , [èŒ`”Ô†]'
		SET @agstrQuery = @agstrQuery + '  , [èŒ`–Šú“ú]'
		SET @agstrQuery = @agstrQuery + '  , [Õ°»ŞID]'
		SET @agstrQuery = @agstrQuery + '  , [XV“ú•t]'
		SET @agstrQuery = @agstrQuery + ')'
		SET @agstrQuery = @agstrQuery + ' SELECT '
		SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
		SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [ì¬“ú]'
		SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [ƒT[ƒo[–¼]'
		SET @agstrQuery = @agstrQuery + '  , [Šé‹ÆCD]'
		SET @agstrQuery = @agstrQuery + '  , [“`•[”Ô†]'
		SET @agstrQuery = @agstrQuery + '  , [s”Ô†]'
		SET @agstrQuery = @agstrQuery + '  , [x•¥•û–@]'
		SET @agstrQuery = @agstrQuery + '  , [x•¥‹àŠz]'
		SET @agstrQuery = @agstrQuery + '  , [èŒ`”Ô†]'
		SET @agstrQuery = @agstrQuery + '  , [èŒ`–Šú“ú]'
		SET @agstrQuery = @agstrQuery + '  , [Õ°»ŞID]'
		SET @agstrQuery = @agstrQuery + '  , [XV“ú•t]'
		SET @agstrQuery = @agstrQuery + ' FROM K_x•¥“`•[MF '
		SET @agstrQuery = @agstrQuery + ' WHERE EXISTS ('
		SET @agstrQuery = @agstrQuery + '  SELECT *'
		SET @agstrQuery = @agstrQuery + '  FROM W_PV_K_x•¥“`•[HF'
	    SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
	    SET @agstrQuery = @agstrQuery + '    AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
	    SET @agstrQuery = @agstrQuery + '    AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
		SET @agstrQuery = @agstrQuery + '    AND [Šé‹ÆCD]    = K_x•¥“`•[MF.Šé‹ÆCD'
		SET @agstrQuery = @agstrQuery + '    AND [“`•[”Ô†]  = K_x•¥“`•[MF.“`•[”Ô†'
		SET @agstrQuery = @agstrQuery + ')'
		
		-- SQLÀs
		EXEC(@agstrQuery)
		IF @@error <> 0 GOTO ErrorProc
	END
	
    /* **************************************** */
    /* *********[SVK_”ƒŠ|Œ³’ ]‚Ö“o˜^ ********** */
    /* **************************************** */
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [SVK_”ƒŠ|Œ³’ ] ( '
	SET @agstrQuery = @agstrQuery + '  SESSIONID '
	SET @agstrQuery = @agstrQuery + '  , [ì¬“ú] '
	SET @agstrQuery = @agstrQuery + '  , [ƒT[ƒo[–¼] '
	SET @agstrQuery = @agstrQuery + '  , [Šé‹ÆCD] '
	SET @agstrQuery = @agstrQuery + '  , [Šé‹Æ–¼Ì] '
	SET @agstrQuery = @agstrQuery + '  , [d“üæCD] '
	SET @agstrQuery = @agstrQuery + '  , [d“üæ–¼] '
	SET @agstrQuery = @agstrQuery + '  , [d“ü‹æ•ª] '
	SET @agstrQuery = @agstrQuery + '  , [d“ü”NŒ“ú] '
	SET @agstrQuery = @agstrQuery + '  , [“`•[”Ô†] '
	SET @agstrQuery = @agstrQuery + '  , [s”Ô†] '
	SET @agstrQuery = @agstrQuery + '  , [¤•i”Ô†] '
	SET @agstrQuery = @agstrQuery + '  , [¤•i–¼] '
	SET @agstrQuery = @agstrQuery + '  , [x•¥‹àŠz] '
	SET @agstrQuery = @agstrQuery + '  , [ÅŒvZ‹æ•ª] '
	SET @agstrQuery = @agstrQuery + ' ) '
	SET @agstrQuery = @agstrQuery + ' SELECT '
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[HF.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æ.Šé‹Æ—ªÌ '
	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[HF.d“üæCD '
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.d“üæ—ªÌ '

	SET @agstrQuery = @agstrQuery + '  , 1 AS d“ü‹æ•ª '

    IF @numOutputTanni = 0 Or @numOutputTanni = 1
	BEGIN
        --o—Í’PˆÊ‚ª“`•[’PˆÊE“`•[–¾×’PˆÊ‚Ìê‡
    	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[HF.x•¥“ú '
    	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[HF.“`•[”Ô† '
	END
    Else
	BEGIN
        --o—Í’PˆÊ‚ª“X•Ü‡Œv‚Ìê‡
    	SET @agstrQuery = @agstrQuery + '  , ''9999/99/99'' AS d“ü”NŒ“ú '
    	SET @agstrQuery = @agstrQuery + '  , 0 AS “`•[”Ô† '
    End
	
    IF @numOutputTanni = 1
	BEGIN
        --o—Í’PˆÊ‚ª“`•[–¾×’PˆÊ‚Ìê‡
    	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[MF.s”Ô† '
    	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[MF.x•¥•û–@ '
    	SET @agstrQuery = @agstrQuery + '  , CASE W_PV_K_x•¥“`•[MF.x•¥•û–@ '
    	SET @agstrQuery = @agstrQuery + '    WHEN 0 THEN ''U''   '
    	SET @agstrQuery = @agstrQuery + '    WHEN 1 THEN ''Œ»‹à''   '
    	SET @agstrQuery = @agstrQuery + '    WHEN 2 THEN ''¬Øè'' '
    	SET @agstrQuery = @agstrQuery + '    WHEN 5 THEN ''’lˆø''   '
    	SET @agstrQuery = @agstrQuery + '    WHEN 4 THEN ''‘ŠE''   '
    	SET @agstrQuery = @agstrQuery + '    WHEN 3 THEN ''èŒ`''   '
    	SET @agstrQuery = @agstrQuery + '    WHEN 6 THEN ''è”—¿'' '
    	SET @agstrQuery = @agstrQuery + '    END '
	END
    Else
	BEGIN
        --o—Í’PˆÊ‚ª“`•[’PˆÊE“X•Ü‡Œv‚Ìê‡
    	SET @agstrQuery = @agstrQuery + '  , 0 AS s”Ô† '
    	SET @agstrQuery = @agstrQuery + '  , NULL AS Šé‹ÆHŞCD '
    	SET @agstrQuery = @agstrQuery + '  , NULL AS Šé‹ÆHŞ–¼Ì '
    END
	
	IF @numOutputTanni = 1
    --o—Í’PˆÊ‚ª“`•[–¾×’PˆÊ‚Ìê‡
	BEGIN
       SET @agstrQuery = @agstrQuery + ' , W_PV_K_x•¥“`•[MF.x•¥‹àŠz '
	END
	ELSE If @numOutputTanni = 0
    --o—Í’PˆÊ‚ª“`•[’PˆÊ‚Ìê‡
	BEGIN
        SET @agstrQuery = @agstrQuery + ' , W_PV_K_x•¥“`•[HF.“`•[‡Œv‹àŠz'
	END
	ELSE 
    --o—Í’PˆÊ‚ª“X•Ü‡Œv‚Ìê‡
	BEGIN
        SET @agstrQuery = @agstrQuery + ' , SUM(W_PV_K_x•¥“`•[HF.“`•[‡Œv‹àŠz) '
	END
	
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.Á”ïÅŒvZ‹æ•ª '


	SET @agstrQuery = @agstrQuery + ' FROM W_PV_K_x•¥“`•[HF WITH(NOLOCK) '

	IF @numOutputTanni = 1
    --o—Í’PˆÊ‚ª“`•[–¾×’PˆÊ‚Ìê‡
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' INNER JOIN W_PV_K_x•¥“`•[MF WITH (NOLOCK) '
		SET @agstrQuery = @agstrQuery + '     ON W_PV_K_x•¥“`•[MF.[SESSIONID] = ''' + @varSessionID +  ''''
		SET @agstrQuery = @agstrQuery + '    AND W_PV_K_x•¥“`•[MF.[ì¬“ú]  = ''' + @varCreateDateTime + ''''
		SET @agstrQuery = @agstrQuery + '    AND W_PV_K_x•¥“`•[MF.[»°ÊŞ°–¼]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND W_PV_K_x•¥“`•[MF.Šé‹ÆCD   = W_PV_K_x•¥“`•[HF.Šé‹ÆCD '
    	SET @agstrQuery = @agstrQuery + '    AND W_PV_K_x•¥“`•[MF.“`•[”Ô† = W_PV_K_x•¥“`•[HF.“`•[”Ô† '
	END

	SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_Šé‹Æ WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '     ON W_PV_K_x•¥“`•[HF.Šé‹ÆCD = M_Šé‹Æ.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_Šé‹Æd“üæ WITH (NOLOCK) '
	SET @agstrQuery = @agstrQuery + '     ON W_PV_K_x•¥“`•[HF.Šé‹ÆCD   = M_Šé‹Æd“üæ.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '    AND W_PV_K_x•¥“`•[HF.d“üæCD = M_Šé‹Æd“üæ.d“üæCD '

    SET @agstrQuery = @agstrQuery + '  WHERE W_PV_K_x•¥“`•[HF.[SESSIONID] = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '    AND W_PV_K_x•¥“`•[HF.[ì¬“ú]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '    AND W_PV_K_x•¥“`•[HF.[»°ÊŞ°–¼]   = ''' + @varServerName + ''''

	IF @numOutputTanni = 2
    --o—Í’PˆÊ‚ª“X•Ü‡Œv‚Ìê‡
	BEGIN
    	SET @agstrQuery = @agstrQuery + 'GROUP BY '
    	SET @agstrQuery = @agstrQuery + '  M_Šé‹Æ.Šé‹Æ—ªÌ '
    	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[HF.Šé‹ÆCD '
    	SET @agstrQuery = @agstrQuery + '  , W_PV_K_x•¥“`•[HF.d“üæCD '
    	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.d“üæ—ªÌ '
    	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.Á”ïÅŒvZ‹æ•ª '
    End
	
	-- SQLÀs
	EXEC(@agstrQuery)
	IF @@error <> 0 GOTO ErrorProc

	Return 0

/* ƒGƒ‰[ˆ— */
ErrorProc:
	RETURN @@error

END
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
