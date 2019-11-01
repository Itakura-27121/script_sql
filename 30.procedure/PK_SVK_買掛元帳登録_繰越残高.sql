if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_SVK_”ƒŠ|Œ³’ “o˜^_ŒJ‰zc‚]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_SVK_”ƒŠ|Œ³’ “o˜^_ŒJ‰zc‚]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PK_SVK_”ƒŠ|Œ³’ “o˜^_ŒJ‰zc‚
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
 *	ŠÖ”–¼		: dbo.PK_SVK_”ƒŠ|Œ³’ “o˜^_ŒJ‰zc‚
 *	‹@”\ŠT—v	: ”ƒŠ|Œ³’ ƒvƒŒƒrƒ…[—p‚Ì“o˜^ƒvƒƒV[ƒWƒƒ[d“ü“`•[“o˜^]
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
 *	        	: Rev 18.3.13 “dq’ •ëˆÄŒŒ‹‡ƒeƒXƒg‚Å‚Ì•s‹ï‡‘Î‰ by “¡–{
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL•¶
	DECLARE @xstrSqlHenpinBairitsu	NVARCHAR(100)
	DECLARE @numWorkCnt             NUMERIC(8,0)	/* ƒ[ƒNŒ‹‰ÊCNT */

	--“X•Ü‚ª‘I‘ğ‚³‚ê‚Ä‚¢‚½‚çˆ—I—¹
	If @numIsExistsSentakuTenpo = 1
		return 0

	--‹àŠz•\¦‹æ•ª‚ª“X•Ü‹àŠz‚Å‚ ‚ê‚Îˆ—I—¹
	If @numKingakuDispKubun = 1
		return 0

	--ƒ[ƒN‚Ö‚ÌÀÑ“o˜^‚ª‚PŒ‚à–³‚¯‚ê‚Îˆ—I—¹
	SELECT @numWorkCnt = COUNT(*)
	FROM SVK_”ƒŠ|Œ³’ 
	WHERE [SESSIONID] = @varSessionID 
	  AND [ì¬“ú]  = @varCreateDateTime 
	  AND [»°ÊŞ°–¼]   = @varServerName

	IF @numWorkCnt = 0
		return 0

	
    SET @xstrSqlHenpinBairitsu = '(CASE WHEN W_PV_S_d“ü“`•[HF.“`•[‹æ•ª = 1 THEN - 1 ELSE 1 END) '
    
    /* **************************************** */
    /* *********[W_PV_S_”ƒŠ|’÷F]‚Ì“o˜^ ******** */
    /* **************************************** */
    SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_PV_S_”ƒŠ|’÷F] ('
	SET @agstrQuery = @agstrQuery + '  SESSIONID'
	SET @agstrQuery = @agstrQuery + '  , [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , [Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + '  , [d“üæCD]'
	SET @agstrQuery = @agstrQuery + '  , [”ƒŠ|’÷”NŒ“ú]'
	SET @agstrQuery = @agstrQuery + '  , [‘OŒ”ƒŠ|c‚]'
	SET @agstrQuery = @agstrQuery + '  , [“–Œd“ü‚]'
	SET @agstrQuery = @agstrQuery + '  , [“–Œd“üÁ”ïÅ‚]'
	SET @agstrQuery = @agstrQuery + '  , [“–Œx•¥‚]'
	SET @agstrQuery = @agstrQuery + '  , [“–Œ”ƒŠ|c‚]'
	SET @agstrQuery = @agstrQuery + '  , [¿‹’÷‘ÎÛ”NŒ]'
	SET @agstrQuery = @agstrQuery + '  , [Õ°»ŞID]'
	SET @agstrQuery = @agstrQuery + '  , [XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' SELECT '
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[d“üæCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[”ƒŠ|’÷”NŒ“ú]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[‘OŒ”ƒŠ|c‚]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[“–Œd“ü‚]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[“–Œd“üÁ”ïÅ‚]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[“–Œx•¥‚]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[“–Œ”ƒŠ|c‚]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[¿‹’÷‘ÎÛ”NŒ]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[Õ°»ŞID]'
	SET @agstrQuery = @agstrQuery + '  , [S_”ƒŠ|’÷F].[XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ' FROM [S_”ƒŠ|’÷F] '
	SET @agstrQuery = @agstrQuery + ' WHERE '
	SET @agstrQuery = @agstrQuery + '      S_”ƒŠ|’÷F.Šé‹ÆCD = ' + CONVERT(varchar,@numKensakuJikkoUserKigyoCode)
	SET @agstrQuery = @agstrQuery + '  AND S_”ƒŠ|’÷F.”ƒŠ|’÷”NŒ“ú <= ''' + @varShiireDateFrom + ''''

	--Šé‹Æd“üæ’PˆÊ‚Åd“ü“úFromˆÈ‘O‚Ì’¼‹ß‚Ìƒf[ƒ^‚ğ‚Á‚Ä‚­‚é
    SET @agstrQuery = @agstrQuery + ' AND NOT EXISTS ('
	SET @agstrQuery = @agstrQuery + '    SELECT *'
	SET @agstrQuery = @agstrQuery + '      FROM S_”ƒŠ|’÷F TMP'
	SET @agstrQuery = @agstrQuery + '      WHERE TMP.Šé‹ÆCD = S_”ƒŠ|’÷F.Šé‹ÆCD'
	SET @agstrQuery = @agstrQuery + '        AND TMP.d“üæCD = S_”ƒŠ|’÷F.d“üæCD'
	SET @agstrQuery = @agstrQuery + '        AND TMP.”ƒŠ|’÷”NŒ“ú > S_”ƒŠ|’÷F.”ƒŠ|’÷”NŒ“ú'
	SET @agstrQuery = @agstrQuery + '        AND TMP.”ƒŠ|’÷”NŒ“ú <= ''' + @varShiireDateFrom + ''''
    SET @agstrQuery = @agstrQuery + ' )'
	
    If @numIsExistsSentakuShiiresaki = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ.[‘I‘ğŠé‹ÆCD]    = S_”ƒŠ|’÷F.Šé‹ÆCD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ.[‘I‘ğd“üæCD]  = S_”ƒŠ|’÷F.d“üæCD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End
	-- SQLÀs
	EXEC(@agstrQuery)	
	IF @@error <> 0 GOTO ErrorProc
	
    /* **************************************** */
    /* *******[W_PV_S_d“ü“`•[HF]‚Ì“o˜^ ******* */
    /* **************************************** */
	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_PV_S_d“ü“`•[HF] ('
	SET @agstrQuery = @agstrQuery + '  [SESSIONID]'
	SET @agstrQuery = @agstrQuery + '  , [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , [Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + '  , [Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [Œ³Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [d“üæ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [“X•ÜCD]'
	SET @agstrQuery = @agstrQuery + '  , [•”–åCD]'
	SET @agstrQuery = @agstrQuery + '  , [d“üæCD]'
	SET @agstrQuery = @agstrQuery + '  , [d“üæ‰c‹ÆŠCD]'
	SET @agstrQuery = @agstrQuery + '  , [‰È–ÚCD]'
	SET @agstrQuery = @agstrQuery + '  , [”­’“ú]'
	SET @agstrQuery = @agstrQuery + '  , [d“ü“ú]'
	SET @agstrQuery = @agstrQuery + '  , [¸Zd“ü“ú]'
	SET @agstrQuery = @agstrQuery + '  , [ŒŸ•i‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [“`•[‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [x•¥‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [“X•Ü“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [“`•[ŠOÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [“`•[ŠOÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [ŒŸ•i“ú]'
	SET @agstrQuery = @agstrQuery + '  , [XVÌ×¸Ş]'
	SET @agstrQuery = @agstrQuery + '  , [“`•[”­s‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [”õl]'
	SET @agstrQuery = @agstrQuery + '  , [“E—vİ’è]'
	SET @agstrQuery = @agstrQuery + '  , [Õ°»ŞID]'
	SET @agstrQuery = @agstrQuery + '  , [XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' SELECT'
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[Œ³Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[d“üæ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“X•ÜCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[•”–åCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[d“üæCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[d“üæ‰c‹ÆŠCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[‰È–ÚCD]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[”­’“ú]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[d“ü“ú]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[¸Zd“ü“ú]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[ŒŸ•i‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“`•[‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[x•¥‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[ŒŸ•i“ú]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[XVÌ×¸Ş]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“`•[”­s‹æ•ª]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[”õl]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[“E—vİ’è]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[Õ°»ŞID]'
	SET @agstrQuery = @agstrQuery + '  , [S_d“ü“`•[HF].[XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ' FROM S_d“ü“`•[HF'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN ( '
	SET @agstrQuery = @agstrQuery + '    SELECT Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '          ,d“üæCD '
	SET @agstrQuery = @agstrQuery + '          ,MAX(”ƒŠ|’÷”NŒ“ú) AS Å‘å’÷”NŒ“ú '
	SET @agstrQuery = @agstrQuery + '      FROM W_PV_S_”ƒŠ|’÷F WITH (NOLOCK) '
    SET @agstrQuery = @agstrQuery + '     WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '       AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '       AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '    GROUP BY Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '           , d“üæCD '    
    SET @agstrQuery = @agstrQuery + ' ) Šé‹Æd“üæ_Å‘å”ƒŠ|’÷ '
	SET @agstrQuery = @agstrQuery + '   ON S_d“ü“`•[HF.Šé‹ÆCD   = Šé‹Æd“üæ_Å‘å”ƒŠ|’÷.Šé‹ÆCD'
	SET @agstrQuery = @agstrQuery + '  AND S_d“ü“`•[HF.d“üæCD = Šé‹Æd“üæ_Å‘å”ƒŠ|’÷.d“üæCD'
	--’n‹æor‹Æ‘ÔƒZƒŒƒNƒg‚Å‘I‘ğ‚ª—L‚Á‚½ê‡Ai‚è‚İ‚Ì‚½‚ß‚ÉM_“X•Ü‚ğJOIN‚·‚é
    If @numIsExistsSentakuGyotai = 1 Or @numIsExistsSentakuChiku = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + ' LEFT JOIN M_“X•Ü '
		SET @agstrQuery = @agstrQuery + '        ON M_“X•Ü.Šé‹ÆCD = S_d“ü“`•[HF.Šé‹ÆCD '
		SET @agstrQuery = @agstrQuery + '       AND M_“X•Ü.“X•ÜCD = S_d“ü“`•[HF.“X•ÜCD '
	END
	SET @agstrQuery = @agstrQuery + ' WHERE '
	SET @agstrQuery = @agstrQuery + '      S_d“ü“`•[HF.Šé‹ÆCD = ' + CONVERT(varchar,@numKensakuJikkoUserKigyoCode)
	SET @agstrQuery = @agstrQuery + '  AND S_d“ü“`•[HF.¸Zd“ü“ú >  ISNULL(Šé‹Æd“üæ_Å‘å”ƒŠ|’÷.Å‘å’÷”NŒ“ú, ''0000/00/00'')  '
	SET @agstrQuery = @agstrQuery + '  AND S_d“ü“`•[HF.¸Zd“ü“ú < ''' + @varShiireDateFrom + ''''
	SET @agstrQuery = @agstrQuery + '  AND S_d“ü“`•[HF.x•¥‹æ•ª = 0 '

    If @numIsExistsSentakuShiiresaki = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ.[‘I‘ğŠé‹ÆCD]    = S_d“ü“`•[HF.Šé‹ÆCD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğd“üæ.[‘I‘ğd“üæCD]  = S_d“ü“`•[HF.d“üæCD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End

    If @numIsExistsSentakuTenpo = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ“X•Ü'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ“X•Ü.[‘I‘ğŠé‹ÆCD] = S_d“ü“`•[HF.Šé‹ÆCD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ“X•Ü.[‘I‘ğ“X•ÜCD] = S_d“ü“`•[HF.“X•ÜCD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End
	
    If @numIsExistsSentakuGyotai = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ‹Æ‘Ô'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ‹Æ‘Ô.[‘I‘ğŠé‹ÆCD]  = S_d“ü“`•[HF.Šé‹ÆCD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ‹Æ‘Ô.[‘I‘ğ‹Æ‘ÔCD]  = M_“X•Ü.‹Æ‘ÔCD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End

    If @numIsExistsSentakuChiku = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ’n‹æ'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ’n‹æ.[‘I‘ğŠé‹ÆCD]  = S_d“ü“`•[HF.Šé‹ÆCD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_”ƒŠ|Œ³’ _ŒŸõğŒ_‘I‘ğ’n‹æ.[‘I‘ğ’n‹æCD]  = M_“X•Ü.’n‹æCD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End

	-- SQLÀs
	EXEC(@agstrQuery)	
	IF @@error <> 0 GOTO ErrorProc
	

    /* **************************************** */
    /* *******[W_PV_K_x•¥“`•[HF]‚Ì“o˜^ ******* */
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

	SET @agstrQuery = @agstrQuery + ' LEFT JOIN ( '
	SET @agstrQuery = @agstrQuery + '    SELECT Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '          ,d“üæCD '
	SET @agstrQuery = @agstrQuery + '          ,MAX(”ƒŠ|’÷”NŒ“ú) AS Å‘å’÷”NŒ“ú '
	SET @agstrQuery = @agstrQuery + '      FROM W_PV_S_”ƒŠ|’÷F WITH (NOLOCK) '
    SET @agstrQuery = @agstrQuery + '     WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '       AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '       AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '    GROUP BY Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '           , d“üæCD '
    SET @agstrQuery = @agstrQuery + ' ) Šé‹Æd“üæ_Å‘å”ƒŠ|’÷ '
	SET @agstrQuery = @agstrQuery + '   ON K_x•¥“`•[HF.Šé‹ÆCD   = Šé‹Æd“üæ_Å‘å”ƒŠ|’÷.Šé‹ÆCD'
	SET @agstrQuery = @agstrQuery + '  AND K_x•¥“`•[HF.d“üæCD = Šé‹Æd“üæ_Å‘å”ƒŠ|’÷.d“üæCD'
	SET @agstrQuery = @agstrQuery + ' WHERE '
	SET @agstrQuery = @agstrQuery + '      K_x•¥“`•[HF.Šé‹ÆCD = ' + CONVERT(varchar,@numKensakuJikkoUserKigyoCode)
	SET @agstrQuery = @agstrQuery + '  AND K_x•¥“`•[HF.x•¥“ú >  ISNULL(Šé‹Æd“üæ_Å‘å”ƒŠ|’÷.Å‘å’÷”NŒ“ú, ''0000/00/00'')  '
	SET @agstrQuery = @agstrQuery + '  AND K_x•¥“`•[HF.x•¥“ú < ''' + @varShiireDateFrom + ''''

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
	SET @agstrQuery = @agstrQuery + '  , [‰È–ÚCD] '
	SET @agstrQuery = @agstrQuery + '  , [“X•ÜCD] '
	SET @agstrQuery = @agstrQuery + '  , [•”–åCD] '
	SET @agstrQuery = @agstrQuery + '  , [d“ü‹æ•ª] '
	SET @agstrQuery = @agstrQuery + '  , [d“ü”NŒ“ú] '
	SET @agstrQuery = @agstrQuery + '  , [“`•[”Ô†] '
	SET @agstrQuery = @agstrQuery + '  , [s”Ô†] '
	SET @agstrQuery = @agstrQuery + '  , [c‚‹àŠz] '
	SET @agstrQuery = @agstrQuery + '  , [ÅŒvZ‹æ•ª] '
	SET @agstrQuery = @agstrQuery + ' ) '
	SET @agstrQuery = @agstrQuery + 'SELECT '
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [ì¬“ú]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æ.Šé‹Æ—ªÌ '
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.d“üæCD '
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.d“üæ—ªÌ '
	SET @agstrQuery = @agstrQuery + '  , 0 '
	SET @agstrQuery = @agstrQuery + '  , 0 '
	SET @agstrQuery = @agstrQuery + '  , 0 '
	SET @agstrQuery = @agstrQuery + '  , CASE WHEN W_PV_S_”ƒŠ|’÷F.”ƒŠ|’÷”NŒ“ú IS NULL THEN 4 '
	SET @agstrQuery = @agstrQuery + '         ELSE CASE WHEN M_Šé‹Æd“üæ.’÷“ú = RIGHT(W_PV_S_”ƒŠ|’÷F.”ƒŠ|’÷”NŒ“ú,2) '
	SET @agstrQuery = @agstrQuery + '                   THEN 3 '
	SET @agstrQuery = @agstrQuery + '                   ELSE 2 END '
	SET @agstrQuery = @agstrQuery + '    END AS d“ü‹æ•ª '
	SET @agstrQuery = @agstrQuery + '  , ''0000/00/00'' '
	SET @agstrQuery = @agstrQuery + '  , 0 '
	SET @agstrQuery = @agstrQuery + '  , 0 '
	SET @agstrQuery = @agstrQuery + '  , ISNULL(W_PV_S_”ƒŠ|’÷F.“–Œ”ƒŠ|c‚,0) + ISNULL(d“ü“`•[‡Œv.‘‡Œv‹àŠz,0) - ISNULL(x•¥“`•[‡Œv.‘‡Œv‹àŠz,0) AS c‚‹àŠz '
	SET @agstrQuery = @agstrQuery + '  , M_Šé‹Æd“üæ.Á”ïÅŒvZ‹æ•ª '
	SET @agstrQuery = @agstrQuery + '  FROM M_Šé‹Æd“üæ '
	SET @agstrQuery = @agstrQuery + '  INNER JOIN M_Šé‹Æ '
	SET @agstrQuery = @agstrQuery + '     ON M_Šé‹Æ.Šé‹ÆCD = M_Šé‹Æd“üæ.Šé‹ÆCD '	
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN W_PV_S_”ƒŠ|’÷F '
    SET @agstrQuery = @agstrQuery + '     ON [W_PV_S_”ƒŠ|’÷F].[SESSIONID] = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '    AND [W_PV_S_”ƒŠ|’÷F].[ì¬“ú]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '    AND [W_PV_S_”ƒŠ|’÷F].[»°ÊŞ°–¼]   = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '    AND M_Šé‹Æd“üæ.Šé‹ÆCD     = W_PV_S_”ƒŠ|’÷F.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '    AND M_Šé‹Æd“üæ.d“üæCD   = W_PV_S_”ƒŠ|’÷F.d“üæCD '
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN ( '
	SET @agstrQuery = @agstrQuery + '    SELECT SESSIONID '
	SET @agstrQuery = @agstrQuery + '          ,ì¬“ú '
	SET @agstrQuery = @agstrQuery + '          ,»°ÊŞ°–¼ '
	SET @agstrQuery = @agstrQuery + '          ,Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '          ,d“üæCD '
	SET @agstrQuery = @agstrQuery + '          ,SUM((ISNULL(W_PV_S_d“ü“`•[HF.“`•[‡Œv‹àŠz,0) + ISNULL(W_PV_S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0)) * ' + @xstrSqlHenpinBairitsu + ') AS ‘‡Œv‹àŠz '
	SET @agstrQuery = @agstrQuery + '      FROM W_PV_S_d“ü“`•[HF '
	SET @agstrQuery = @agstrQuery + '     WHERE [W_PV_S_d“ü“`•[HF].[¸Zd“ü“ú] < ''' + @varShiireDateFrom + ''''
	SET @agstrQuery = @agstrQuery + '  GROUP BY SESSIONID '
	SET @agstrQuery = @agstrQuery + '          ,ì¬“ú '
	SET @agstrQuery = @agstrQuery + '          ,»°ÊŞ°–¼ '
	SET @agstrQuery = @agstrQuery + '          ,Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '          ,d“üæCD '
	SET @agstrQuery = @agstrQuery + '  ) d“ü“`•[‡Œv '
    SET @agstrQuery = @agstrQuery + '     ON d“ü“`•[‡Œv.[SESSIONID] = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '    AND d“ü“`•[‡Œv.[ì¬“ú]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '    AND d“ü“`•[‡Œv.[»°ÊŞ°–¼]   = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '    AND d“ü“`•[‡Œv.[Šé‹ÆCD]    = M_Šé‹Æd“üæ.Šé‹ÆCD  '
	SET @agstrQuery = @agstrQuery + '    AND d“ü“`•[‡Œv.[d“üæCD]  = M_Šé‹Æd“üæ.d“üæCD '
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN ( '
	SET @agstrQuery = @agstrQuery + '    SELECT SESSIONID '
	SET @agstrQuery = @agstrQuery + '          ,ì¬“ú '
	SET @agstrQuery = @agstrQuery + '          ,»°ÊŞ°–¼ '
	SET @agstrQuery = @agstrQuery + '          ,Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '          ,d“üæCD '
	SET @agstrQuery = @agstrQuery + '          ,SUM(ISNULL(W_PV_K_x•¥“`•[HF.“`•[‡Œv‹àŠz,0)) AS ‘‡Œv‹àŠz '
	SET @agstrQuery = @agstrQuery + '      FROM  W_PV_K_x•¥“`•[HF '
	SET @agstrQuery = @agstrQuery + '     WHERE [W_PV_K_x•¥“`•[HF].[x•¥“ú] < ''' + @varShiireDateFrom + ''''
	SET @agstrQuery = @agstrQuery + '  GROUP BY SESSIONID '
	SET @agstrQuery = @agstrQuery + '          ,ì¬“ú '
	SET @agstrQuery = @agstrQuery + '          ,»°ÊŞ°–¼ '
	SET @agstrQuery = @agstrQuery + '          ,Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '          ,d“üæCD '
	SET @agstrQuery = @agstrQuery + '  ) x•¥“`•[‡Œv '
    SET @agstrQuery = @agstrQuery + '     ON x•¥“`•[‡Œv.[SESSIONID] = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '    AND x•¥“`•[‡Œv.[ì¬“ú]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '    AND x•¥“`•[‡Œv.[»°ÊŞ°–¼]   = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '    AND x•¥“`•[‡Œv.[Šé‹ÆCD]    = M_Šé‹Æd“üæ.Šé‹ÆCD  '
	SET @agstrQuery = @agstrQuery + '    AND x•¥“`•[‡Œv.[d“üæCD]  = M_Šé‹Æd“üæ.d“üæCD '
	SET @agstrQuery = @agstrQuery + ' WHERE M_Šé‹Æd“üæ.Šé‹ÆCD = ' + CONVERT(varchar,@numKensakuJikkoUserKigyoCode)
	SET @agstrQuery = @agstrQuery + '   AND EXISTS ( '
	SET @agstrQuery = @agstrQuery + '       SELECT ''X'' '
	SET @agstrQuery = @agstrQuery + '         FROM SVK_”ƒŠ|Œ³’  '
	SET @agstrQuery = @agstrQuery + '        WHERE SESSIONID   = ''' + @varSessionId + ''''
    SET @agstrQuery = @agstrQuery + '          AND [ì¬“ú]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '          AND [»°ÊŞ°–¼]   = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '          AND Šé‹ÆCD      = M_Šé‹Æd“üæ.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + '          AND d“üæCD    = M_Šé‹Æd“üæ.d“üæCD '
	SET @agstrQuery = @agstrQuery + '  ) '
	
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
