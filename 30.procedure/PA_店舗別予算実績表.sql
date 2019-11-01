SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


/****** ƒIƒuƒWƒFƒNƒg :  ƒXƒgƒAƒh ƒvƒƒV[ƒWƒƒ dbo.PA_“X•Ü•Ê—\ZÀÑ•\    ƒXƒNƒŠƒvƒg“ú•t : 2005/02/10 18:14 ******/


ALTER   PROCEDURE PA_“X•Ü•Ê—\ZÀÑ•\
	@KigyoCd 			int			/* Šé‹ÆCD */
	,@vcrTaisyobi_From  		varchar(10) 		/* ‘ÎÛ“úFrom */
	,@vcrTaisyobi_To  		varchar(10)   		/* ‘ÎÛ“úTo */
	,@vcrTaisyobiZen_From  	varchar(10) 		/* ‘O”N‘ÎÛ“úFrom */
	,@vcrTaisyobiZen_To  	varchar(10)   		/* ‘O”N‘ÎÛ“úTo */
	,@SortCd			int			/* ƒ\[ƒg‡ */   	
	,@KensakuJyouken		int			/* ŒŸõğŒ */
	,@vcrUriage				varchar(6)			/*”„ã‹àŠz*/
	,@SessionID 			varchar(20) 		/* ¾¯¼®İID */
	,@SakuseiYMD 		varchar(19)		/* ì¬“ú */
AS

/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼		: PA_“X•Ü•Ê—\ZÀÑ•\
//  ”Å”		: 001
//  ‹@”\ŠT—v		: “X•Ü•Ê—\ZÀÑ•\WKÃ°ÌŞÙ‚Ìì¬
//  ˆø”		: 
//  –ß‚è’l		:
//  ”õl		:
//  XV—š—ğ@	: 2001/11/05 Rev 1.0.0 by ‹{é
//              : 2006/03/22 Rev 6.3.22 ƒoƒO‘Î‰ by ˆÀ”{
//  XV—š—ğ@@: 2008/04/07 Rev 8.4.7 ‘”„ã/ƒ”„ã Ø‚è‘Ö‚¦‹@”\’Ç‰Á‘Î‰ by ‘å’ë
/ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ*/

SET NoCount ON

/*------------------------------*/
/*		’è‹`		*/
/*------------------------------*/
/* ‹¤’Ê•Ï” */
DECLARE @intError		int		/* ´×°º°ÄŞ */
DECLARE @R_value		int		/* –ß‚è’l */
DECLARE @agstrQuery 		nvarchar(4000)	/* SQL•¶ */
DECLARE @agstrSELECT 		nvarchar(4000)	/* SELECT‹å */
DECLARE @agstrWHERE 		nvarchar(4000)	/* WHERE‹å */
DECLARE @agstrWHERE_YOSAN 	nvarchar(4000)	/* WHERE‹å */
DECLARE @agstrWHERE_ZEN 	nvarchar(4000)	/* WHERE‹å */
DECLARE @agstrFROM  		nvarchar(4000)	/* FROM‹å */
DECLARE @agstrORDER 		nvarchar(4000)	/* ORDER‹å */
DECLARE @intIdx 		int		/* ƒ‹[ƒvƒJƒEƒ“ƒ^ */
DECLARE @intStart 		int		/* ŠJn•¶šˆÊ’u */ 
DECLARE @numTenpoCd 		numeric(5,0)	/* “X•ÜCD */
DECLARE @vcrTenpoNm 		varchar(50)	/* “X•Ü–¼Ì */
DECLARE @numY_Kyakusu 		numeric(10,0)	/* —\Z‹q” */
DECLARE @numY_Kingaku 		numeric(13,0)	/* —\Z‹àŠz */
DECLARE @numJ_Kyakusu 		numeric(10,0)	/* ÀÑ‹q” */
DECLARE @numJ_Kingaku 		numeric(13,0)	/* ÀÑ‹àŠz */
DECLARE @numZJ_Kyakusu 		numeric(10,0)	/* ‘O”NÀÑ‹q” */
DECLARE @numZJ_Kingaku 		numeric(13,0)	/* ‘O”NÀÑ‹àŠz */
DECLARE @numJissekiDay            numeric(4,0) /* —\Z“ú” */
DECLARE @numZennenDay           numeric(4,0) /* ÀÑ“ú” */
DECLARE @numYosanDay             numeric(4,0) /* ‘O”N“ú” */
DECLARE @numY_Tanka 		numeric(13,0)	/* ÀÑ‹àŠz */
DECLARE @numJ_Tanka 		numeric(13,0)	/* ÀÑ‹àŠz */
DECLARE @numZ_Tanka 		numeric(13,0)	/* ÀÑ‹àŠz */
DECLARE @numSortcd                 numeric(5,0) /* ƒ\[ƒgCD */
DECLARE @vcrSortNM                 varchar(20) /* –¼Ì */
DECLARE @LoopCnt			numeric(1,0)  /*ƒ‹[ƒvƒJƒEƒ“ƒ^‚Q*/

DECLARE @numY_KyakusuG 	numeric(10,0)	/* —\Z‹q”‡Œv */
DECLARE @numY_KingakuG 		numeric(13,0)	/* —\Z‹àŠz‡Œv */
DECLARE @numJ_KyakusuG 	numeric(10,0)	/* ÀÑ‹q”‡Œv */
DECLARE @numJ_KingakuG 		numeric(13,0)	/* ÀÑ‹àŠz‡Œv */
DECLARE @numZJ_KyakusuG 	numeric(10,0)	/* ‘O”N‹q”‡Œv */
DECLARE @numZJ_KingakuG 	numeric(13,0)	/* ‘O”N‹àŠz‡Œv */
DECLARE @numJissekiDayG            numeric(4,0) /* —\Z“ú”‡Œv */
DECLARE @numZennenDayG           numeric(4,0) /* ÀÑ“ú”‡Œv */
DECLARE @numYosanDayG             numeric(4,0) /* ‘O”N“ú”‡Œv */

DECLARE @numY_KyakusuSG 	numeric(10,0)	/* —\Z‹q”‘‡Œv */
DECLARE @numY_KingakuSG 		numeric(13,00)	/* —\Z‹àŠz‘‡Œv */
DECLARE @numJ_KyakusuSG 	numeric(10,0)	/* ÀÑ‹q”‘‡Œv */
DECLARE @numJ_KingakuSG 		numeric(13,0)	/* ÀÑ‹àŠz‘‡Œv */
DECLARE @numZJ_KyakusuSG 	numeric(10,0)	/* ‘O”N‹q”‘‡Œv */
DECLARE @numZJ_KingakuSG 	numeric(13,0)	/* ‘O”N‹àŠz‘‡Œv */
DECLARE @numJissekiDaySG            numeric(4,0) /* —\Z“ú”‘‡Œv */
DECLARE @numZennenDaySG           numeric(4,0) /* ÀÑ“ú”‘‡Œv */
DECLARE @numYosanDaySG             numeric(4,0) /* ‘O”N“ú”‘‡Œv */

DECLARE @WkSortcd			numeric(5,0)	/*¬cd */
DECLARE @WkSortNM			varchar(20)	/* ¬–¼Ì */
/* ˆêƒe[ƒuƒ‹ì¬ */

CREATE TABLE #ICHIJI_Tbl(
    “X•ÜCD		numeric(5,0)
   ,“X•Ü–¼Ì  		varchar(50)
   ,ƒ\[ƒgCD		numeric(5,0)
   ,–¼Ì		varchar(20)
   ,—\Z‹q”  		numeric(10,0)
   ,—\Z‹àŠz		numeric(13,0)
   ,—\Z‹q’P‰¿	numeric(20,0)
   ,—\Z“ú”      numeric(4,0)
   ,ÀÑ‹q”		numeric(10,0)
   ,ÀÑ‹àŠz		numeric(13,0)
   ,ÀÑ‹q’P‰¿	numeric(20,0)
   ,ÀÑ“ú”      numeric(4,0)
   ,‘O”N‹q”	numeric(10,0)
   ,‘O”N‹àŠz	numeric(13,0)
   ,‘O”N‹q’P‰¿   numeric(20,0)
   ,‘O”N“ú”      numeric(4,0)
)

/*------------------------------------------------------------------------*/
/* WHERE‹åì¬                                                                                                         */
/*------------------------------------------------------------------------*/
IF @KensakuJyouken = 1
BEGIN
	SET @agstrWHERE = 'FROM A_Œ•Ê”„ãF WHERE ' +
				'”„ã”N“x >=' + '' + @vcrTaisyobi_From + '' + ' AND ' +
				'”„ã”N“x <=' + '' + @vcrTaisyobi_To + '' + ''  
	SET @agstrWHERE_ZEN = 'FROM A_Œ•Ê”„ãF WHERE   ' +
				'”„ã”N“x >=' + '' + @vcrTaisyobiZen_From + '' + ' AND ' +
				'”„ã”N“x <=' + '' + @vcrTaisyobiZen_To + '' + ''  
	SET @agstrWHERE_YOSAN =  'FROM A_Œ•Ê”„ã—\ZF WHERE  ' +
				'”„ã”N“x >=' + '' + @vcrTaisyobi_From + '' + ' AND ' +
				'”„ã”N“x <=' + '' + @vcrTaisyobi_To + '' + ''  
END
IF @KensakuJyouken = 2
BEGIN
	SET @agstrWHERE = 'FROM A_Œ•Ê”„ãF WHERE  ' +
				'”„ã”NŒ >=' + '''' + @vcrTaisyobi_From + '''' + ' AND ' +
				'”„ã”NŒ <=' + '''' + @vcrTaisyobi_To + '''' + ''  
	SET @agstrWHERE_ZEN = 'FROM A_Œ•Ê”„ãF WHERE   ' +
				'”„ã”NŒ >=' + '''' + @vcrTaisyobiZen_From + '''' + ' AND ' +
				'”„ã”NŒ <=' + '''' + @vcrTaisyobiZen_To + '''' + ''  
	SET @agstrWHERE_YOSAN =  'FROM A_Œ•Ê”„ã—\ZF WHERE  ' +
				'”„ã”NŒ >=' + '''' + @vcrTaisyobi_From + '''' + ' AND ' +
				'”„ã”NŒ <=' + '''' + @vcrTaisyobi_To + '''' + ''  
END
IF @KensakuJyouken = 3
BEGIN
	SET @agstrWHERE = 'FROM A_“ú•Ê”„ãF WHERE   ' +
				'”„ã“ú >=' + '''' + @vcrTaisyobi_From + '''' + ' AND ' +
				'”„ã“ú <=' + '''' + @vcrTaisyobi_To + '''' + ''  
	SET @agstrWHERE_ZEN = 'FROM A_“ú•Ê”„ãF WHERE   ' +
				'”„ã“ú>=' + '''' + @vcrTaisyobiZen_From + '''' + ' AND ' +
				'”„ã“ú<=' + '''' + @vcrTaisyobiZen_To + '''' + ''  
	SET @agstrWHERE_YOSAN =  'FROM A_“ú•Ê”„ã—\ZF WHERE   ' +
				'”„ã“ú>=' + '''' + @vcrTaisyobi_From + '''' + ' AND ' +
				'”„ã“ú<=' + '''' + @vcrTaisyobi_To + '''' + ''  
END
IF @SortCd = 1
BEGIN 
	SET @agstrSELECT = 'M_“X•Ü.‹Æ‘ÔCD,M_‹Æ‘Ô.‹Æ‘Ô–¼Ì,'
	SET @agstrFROM = 'LEFT JOIN M_‹Æ‘Ô ON ' +
				'M_“X•Ü.Šé‹ÆCD = M_‹Æ‘Ô.Šé‹ÆCD AND ' +	
				'M_“X•Ü.‹Æ‘ÔCD = M_‹Æ‘Ô.‹Æ‘ÔCD ' 
	SET @agstrORDER = ' M_‹Æ‘Ô.‹Æ‘ÔCD,M_“X•Ü.“X•ÜCD  '
END
IF @SortCd = 2
BEGIN
	SET @agstrSELECT = 'M_“X•Ü.’n‹æCD,M_’n‹æ.’n‹æ–¼Ì,'
	SET @agstrFROM = 'LEFT JOIN M_’n‹æ ON ' +
				'M_“X•Ü.Šé‹ÆCD = M_’n‹æ.Šé‹ÆCD AND ' +	
				'M_“X•Ü.’n‹æCD = M_’n‹æ.’n‹æCD ' 
	SET @agstrORDER = ' M_’n‹æ.’n‹æCD,M_“X•Ü.“X•ÜCD '
END
/*------------------------------------------------------------------------*/
/*    @ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„ãFAA_“ú•Ê”„ã—\ZF‚Ìî•ñ‚ğ“o˜^                                       */
/*------------------------------------------------------------------------*/	
	SET @agstrQuery = 'INSERT INTO #ICHIJI_Tbl (' +
				'“X•ÜCD,“X•Ü–¼Ì,ƒ\[ƒgCD,–¼Ì,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú” ' +
				') ' + 
			          'SELECT M_“X•Ü.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,'+
				@agstrSELECT  +
				'CASE WHEN —\Z.‹q” IS NULL THEN 0 ELSE  —\Z.‹q” END AS —\Z‹q”,' +
				'CASE WHEN —\Z.‹àŠz IS NULL THEN 0 ELSE  —\Z.‹àŠz END AS —\Z‹àŠz,' +
				'CASE WHEN —\Z.‹q’P‰¿ IS NULL THEN 0 ELSE  —\Z.‹q’P‰¿ END AS —\Z‹q’P‰¿,' +
				'CASE WHEN —\Z.“ú” IS NULL THEN 0 ELSE  —\Z.“ú” END AS —\Z“ú”,' +
				'CASE WHEN  ÀÑ.‹q” IS NULL THEN 0 ELSE ÀÑ.‹q” END AS ÀÑ‹q”,' +
				'CASE WHEN  ÀÑ.‹àŠz IS NULL THEN 0 ELSE ÀÑ.‹àŠz END AS ÀÑ‹àŠz,' +
				'CASE WHEN ÀÑ.‹q’P‰¿ IS NULL THEN 0 ELSE  ÀÑ.‹q’P‰¿ END AS ÀÑ‹q’P‰¿,' +
				'CASE WHEN ÀÑ.“ú” IS NULL THEN 0 ELSE  ÀÑ.“ú” END AS ÀÑ“ú”,' +
				'CASE WHEN ‘O”N.‹q” IS NULL THEN 0 ELSE ‘O”N.‹q” END AS ‘O”N‹q”,' +
				'CASE WHEN ‘O”N.‹àŠz IS NULL THEN 0 ELSE ‘O”N.‹àŠz END AS ‘O”N‹àŠz,' +
				'CASE WHEN ‘O”N.‹q’P‰¿ IS NULL THEN 0 ELSE  ‘O”N.‹q’P‰¿ END AS AS‘O”N‹q’P‰¿,' +
				'CASE WHEN ‘O”N.“ú” IS NULL THEN 0 ELSE  ‘O”N.“ú” END AS ‘O”N“ú” ' +
				'FROM M_“X•Ü ' +
				'LEFT JOIN (SELECT Šé‹ÆCD,“X•ÜCD,COUNT(Šé‹ÆCD) AS “ú”, ' +
				'SUM(‹q”) AS ‹q”,SUM(‹àŠz) AS ‹àŠz,' +
				'CASE WHEN SUM(‹àŠz) = 0 THEN 0 ELSE  ' +
				'	CASE WHEN SUM(‹q”) = 0 THEN 0 ELSE ' + 
				'	round(SUM(‹àŠz)/SUM(‹q”),0) END ' +
				'END AS ‹q’P‰¿ ' +	
				@agstrWHERE_YOSAN  +
				'GROUP BY Šé‹ÆCD,“X•ÜCD) AS —\Z ON  ' +
				'M_“X•Ü.Šé‹ÆCD = —\Z.Šé‹ÆCD AND ' +
				'M_“X•Ü.“X•ÜCD = —\Z.“X•ÜCD ' +
				'LEFT JOIN (SELECT Šé‹ÆCD,“X•ÜCD,COUNT(Šé‹ÆCD) AS “ú”, ' +
				'SUM(‹q”) AS ‹q”,SUM(' + @vcrUriage + ') AS ‹àŠz,' +
				'CASE WHEN SUM(' + @vcrUriage + ') = 0 THEN 0 ELSE  ' +
				'	CASE WHEN SUM(‹q”) = 0 THEN 0 ELSE ' + 
				'	round(SUM(' + @vcrUriage + ')/SUM(‹q”),0) END ' +
				'END AS ‹q’P‰¿ ' +	
				@agstrWHERE  +
				'GROUP BY Šé‹ÆCD,“X•ÜCD) AS ÀÑ ON  ' +

				'M_“X•Ü.Šé‹ÆCD = ÀÑ.Šé‹ÆCD AND ' +
				'M_“X•Ü.“X•ÜCD = ÀÑ.“X•ÜCD ' +
				'LEFT JOIN (SELECT Šé‹ÆCD,“X•ÜCD,COUNT(Šé‹ÆCD) AS “ú”, ' +
				'SUM(‹q”) AS ‹q”,SUM(' + @vcrUriage + ') AS ‹àŠz,' +
				'CASE WHEN SUM(' + @vcrUriage + ') = 0 THEN 0 ELSE  ' +
				'	CASE WHEN SUM(‹q”) = 0 THEN 0 ELSE ' + 
				'	round(SUM(' + @vcrUriage + ')/SUM(‹q”),0) END ' +
				'END AS ‹q’P‰¿ ' +	
				@agstrWHERE_ZEN  +
				'GROUP BY Šé‹ÆCD,“X•ÜCD) AS ‘O”N ON  ' +
				'M_“X•Ü.Šé‹ÆCD = ‘O”N.Šé‹ÆCD AND ' +
				'M_“X•Ü.“X•ÜCD = ‘O”N.“X•ÜCD ' +	
				@agstrFROM + 
				' WHERE ' +
				'M_“X•Ü.Šé‹ÆCD =' + CONVERT(varchar,@KigyoCd) + ' AND M_“X•Ü.“X•Ü‹æ•ª = 0 ' +
				'ORDER BY ' +
				@agstrORDER  
SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 112 
/*------------------------------------------------------------------------*/
/*                WKƒe[ƒuƒ‹ƒNƒŠƒA	                                                                               */
/*------------------------------------------------------------------------*/
SET @intError = 0
DELETE FROM WA_“X•Ü•Ê—\ZÀÑ•\ where SESSIONID = @SessionID and ì¬“ú = @SakuseiYMD
SET @intError = @@error 
IF @intError <> 0 RETURN 113
/*------------------------------------------------------------------------*/
/* 	    @            WKÃ°ÌŞÙ‚Öˆêƒe[ƒuƒ‹‚Ìî•ñ‚ğ“o˜^                                                  */
/*------------------------------------------------------------------------*/
DECLARE csrTenpo CURSOR FOR
SELECT 
	“X•ÜCD,“X•Ü–¼Ì,ƒ\[ƒgCD,–¼Ì
  	,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”
   	,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”
   	,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú” 
FROM 
	#ICHIJI_Tbl
ORDER BY 
	ƒ\[ƒgCD,“X•ÜCD

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrTenpo

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrTenpo INTO
   @numTenpoCd,@vcrTenpoNm,@numSortcd,@vcrSortNM
   ,@numY_Kyakusu,@numY_Kingaku,@numY_Tanka,@numYosanDay
   ,@numJ_Kyakusu,@numJ_Kingaku,@numJ_Tanka,@numJissekiDay
   ,@numZJ_Kyakusu,@numZJ_Kingaku,@numZ_Tanka,@numZennenDay

IF @@FETCH_STATUS = 0 
BEGIN
	SET @intError = 0		/* ¬Œ©o‚µ */
	INSERT INTO 
		WA_“X•Ü•Ê—\ZÀÑ•\
		(SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,WŒvÌ×¸Ş,SortCD,SortNM,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”
		,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú”)
	VALUES (@SessionID,@SakuseiYMD,@KigyoCd,@numTenpoCd,'Œ©o‚µ',0,@numSortcd,@vcrSortNM,0,0,0,0,0,0,0,0,0,0,0,0)
	SET @intError = @@error 
	IF @intError <> 0 RETURN 110
	
	SET @numY_KyakusuG = 0
	SET @numY_KingakuG = 0
	SET @numJ_KyakusuG = 0 	
	SET @numJ_KingakuG =0 		
	SET @numZJ_KyakusuG = 0	
	SET @numZJ_KingakuG = 0	
	SET @numJissekiDayG = 0    
	SET @numZennenDayG = 0       
	SET @numYosanDayG = 0        
	
	SET @numY_KyakusuSG = 0
	SET @numY_KingakuSG = 0
	SET @numJ_KyakusuSG = 0 	
	SET @numJ_KingakuSG =0 		
	SET @numZJ_KyakusuSG = 0	
	SET @numZJ_KingakuSG = 0	
	SET @numJissekiDaySG = 0    
	SET @numZennenDaySG = 0       
	SET @numYosanDaySG = 0        
	
	SET @WkSortcd = @numSortcd
	SET @WkSortNM = @vcrSortNM
	
	/* Œ”•ªŒJ‚è•Ô‚· */
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		IF  @numSortcd <> @WkSortcd
		BEGIN 
			SET @intError = 0	 /* ¬Œ©o‚µ */
			INSERT INTO
				WA_“X•Ü•Ê—\ZÀÑ•\
			(SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,WŒvÌ×¸Ş,SortCD,SortNM,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”
			,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú”)
			VALUES
			(@SessionID,@SakuseiYMD,@KigyoCd,0,'¬Œv',2,@WkSortcd,@WkSortNM,@numY_KyakusuG,@numY_KingakuG
			 ,0,@numYosanDayG,@numJ_KyakusuG,@numJ_KingakuG,0,@numJissekiDayG,@numZJ_KyakusuG
		           ,@numZJ_KingakuG,0,@numZennenDayG)
			SET @intError = @@error 
			IF @intError <> 0 RETURN 120
			
			SET @intError = 0	/* ¬‡Œv */
			INSERT INTO 
				WA_“X•Ü•Ê—\ZÀÑ•\
			(SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,WŒvÌ×¸Ş,SortCD,SortNM,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”
			,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú”)
			VALUES 
			 (@SessionID,@SakuseiYMD,@KigyoCd,@numTenpoCd,'Œ©o‚µ',0,@numSortcd,@vcrSortNM,0,0,0,0,0,0,0,0,0,0,0,0)
			SET @intError = @@error 
			IF @intError <> 0 RETURN 121
			
			SET @numY_KyakusuG = 0
			SET @numY_KingakuG = 0
			SET @numJ_KyakusuG = 0 	
			SET @numJ_KingakuG =0 		
			SET @numZJ_KyakusuG = 0	
			SET @numZJ_KingakuG = 0	
			SET @numJissekiDayG = 0    
			SET @numZennenDayG = 0       
			SET @numYosanDayG = 0        
			SET @WkSortcd = @numSortcd
			SET @WkSortNM = @vcrSortNM
		END
		SET @intError = 0
		INSERT INTO  
			WA_“X•Ü•Ê—\ZÀÑ•\
		(SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,WŒvÌ×¸Ş,SortCD,SortNM,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”
		,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú”)
		VALUES
		(@SessionID,@SakuseiYMD,@KigyoCd,@numTenpoCd,@vcrTenpoNm,1,@numSortcd,@vcrSortNM,@numY_Kyakusu
		 ,@numY_Kingaku,@numY_Tanka,@numYosanDay,@numJ_Kyakusu,@numJ_Kingaku,@numJ_Tanka,@numJissekiDay
	           ,@numZJ_Kyakusu,@numZJ_Kingaku,@numZ_Tanka,@numZennenDay)
		
		SET @intError = @@error 
		IF @intError <> 0 RETURN 120
		
		SET @numY_KyakusuG = @numY_KyakusuG + @numY_Kyakusu
		SET @numY_KingakuG = @numY_KingakuG + @numY_Kingaku
		SET @numJ_KyakusuG = @numJ_KyakusuG + @numJ_Kyakusu 	
		SET @numJ_KingakuG =@numJ_KingakuG + @numJ_Kingaku 		
		SET @numZJ_KyakusuG = @numZJ_KyakusuG + @numZJ_Kyakusu	
		SET @numZJ_KingakuG = @numZJ_KingakuG + @numZJ_Kingaku	
	/*	SET @numJissekiDayG = @numJissekiDayG + @numJissekiDay    */
	/*	SET @numZennenDayG = @numZennenDayG + @numZennenDay       */
	/*	SET @numYosanDayG = @numYosanDayG + @numYosanDay     	*/
		
		SET @numY_KyakusuSG = @numY_KyakusuSG + @numY_Kyakusu
		SET @numY_KingakuSG = @numY_KingakuSG + @numY_Kingaku
		SET @numJ_KyakusuSG = @numJ_KyakusuSG + @numJ_Kyakusu 	
		SET @numJ_KingakuSG =@numJ_KingakuSG + @numJ_Kingaku 		
		SET @numZJ_KyakusuSG = @numZJ_KyakusuSG + @numZJ_Kyakusu	
		SET @numZJ_KingakuSG = @numZJ_KingakuSG + @numZJ_Kingaku	
	/*	SET @numJissekiDaySG = @numJissekiDaySG + @numJissekiDay    */
	/*	SET @numZennenDaySG = @numZennenDaySG + @numZennenDay       */
	/*	SET @numYosanDaySG = @numYosanDaySG + @numYosanDay        */
	
		/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
		FETCH NEXT FROM csrTenpo INTO
		     @numTenpoCd,@vcrTenpoNm,@numSortcd,@vcrSortNM
		   ,@numY_Kyakusu,@numY_Kingaku,@numY_Tanka,@numYosanDay
		   ,@numJ_Kyakusu,@numJ_Kingaku,@numJ_Tanka,@numJissekiDay
		   ,@numZJ_Kyakusu,@numZJ_Kingaku,@numZ_Tanka,@numZennenDay
	END
		
	SET @intError = 0		/* ¬‡Œv */
	INSERT INTO
		WA_“X•Ü•Ê—\ZÀÑ•\
	(SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,WŒvÌ×¸Ş,SortCD,SortNM,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”
	,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú”)
	VALUES
	(@SessionID,@SakuseiYMD,@KigyoCd,0,'¬Œv',2,@WkSortcd,@WkSortNM,@numY_KyakusuG,@numY_KingakuG
	 ,0,@numYosanDayG,@numJ_KyakusuG,@numJ_KingakuG,0,@numJissekiDayG,@numZJ_KyakusuG
           ,@numZJ_KingakuG,0,@numZennenDayG)
	SET @intError = @@error 
	IF @intError <> 0 RETURN 122
	
	SET @intError = 0		/* ‘‡Œv*/
	INSERT INTO 
		WA_“X•Ü•Ê—\ZÀÑ•\
	(SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,WŒvÌ×¸Ş,SortCD,SortNM,—\Z‹q”,—\Z‹àŠz,—\Z‹q’P‰¿,—\Z“ú”
	,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‹q’P‰¿,ÀÑ“ú”,‘O”N‹q”,‘O”N‹àŠz,‘O”N‹q’P‰¿,‘O”N“ú”)
	VALUES 
	(@SessionID,@SakuseiYMD,@KigyoCd,0,'‘‡Œv',3,@WkSortcd,@WkSortNM,@numY_KyakusuSG,@numY_KingakuSG,0,@numYosanDaySG
   	 ,@numJ_KyakusuSG,@numJ_KingakuSG,0,@numJissekiDaySG,@numZJ_KyakusuSG,@numZJ_KingakuSG
	 ,0,@numZennenDaySG)
	SET @intError = @@error 
	IF @intError <> 0 RETURN 123

END

/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */
Close csrTenpo
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrTenpo







GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


