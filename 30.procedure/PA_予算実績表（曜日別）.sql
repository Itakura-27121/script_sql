if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_—j“ú•Ê—\ZÀÑ•\]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_—j“ú•Ê—\ZÀÑ•\]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE PA_—j“ú•Ê—\ZÀÑ•\
	 @KigyoCd 			int			/* Šé‹ÆCD */
	,@TaisyoKikan       varchar(47) /* ‘ÎÛŠúŠÔ */
	,@vcrTaisyobi_From  		varchar(10) 		/* ‘ÎÛ“úFrom */
	,@vcrTaisyobi_To  		varchar(10)   		/* ‘ÎÛ“úTo */
	,@vcrTaisyobiZen_From  	varchar(10) 		/* ‘O”N‘ÎÛ“úFrom */
	,@vcrTaisyobiZen_To  	varchar(10)   		/* ‘O”N‘ÎÛ“úTo */
	,@TenpoCdData 		varchar(800)		/* ŠY“–“X•ÜCD (4)~Œ”•ª */
	,@GokeiFlg 			int			/* ‘‡Œv‚ğo—Í‚·‚é‚©”Û‚©‚ÌÌ×¸Ş */   	
	,@SortNm 			varchar(10) /* o—Í‡ */   
	,@BHolidayFlg		int			/* ‘O‹x“úWŒvÌ×¸Ş */ 	
	,@SessionID 			varchar(20) 		/* ¾¯¼®İID */
	,@SakuseiYMD 		varchar(19)		/* ì¬“ú */
AS

/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼		: PA_—j“ú•Ê•Ê—\ZÀÑ•\
//  ”Å”		: 001
//  ‹@”\ŠT—v		: —j“ú•Ê—\ZÀÑ•\—pWKÃ°ÌŞÙ‚Ìì¬
//  ˆø”		: 
//  –ß‚è’l		:
//  ”õl		:
//  XV—š—ğ@	: 2001/10/24 Ver 001 by ‹{é
//  XV—š—ğ@	: 2003/08/01 Ver 3.8.1 WKíœ --> íœ@by R‘º
//  XV—š—ğ@	: 2008/06/20 Ver 8.6.20 ‹x‘O“ú‘Î‰ by M.Iiduka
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
DECLARE @agstrJOIN_BHOLIDAY nvarchar(4000)	/* JOIN‹å(‹x‘O“úæ“¾) */
DECLARE @intIdx 		int		/* ƒ‹[ƒvƒJƒEƒ“ƒ^ */
DECLARE @intStart 		int		/* ŠJn•¶šˆÊ’u */
DECLARE @numTenpoCd_SQL 	numeric(4,0)    /* “X•ÜCD */ 
DECLARE @numTenpoCd 		numeric(4,0)	/* “X•ÜCD */
DECLARE @vcrKigyoNm 		varchar(50)	/* Šé‹Æ–¼Ì */
DECLARE @vcrTenpoNm 		varchar(50)	/* “X•Ü–¼Ì */
DECLARE @numY_Kyakusu 		numeric(7,0)	/* —\Z‹q” */
DECLARE @numY_Kingaku 		numeric(10,0)	/* —\Z‹àŠz */
DECLARE @numJ_Kyakusu 		numeric(7,0)	/* ÀÑ‹q” */
DECLARE @numJ_Kingaku 		numeric(10,0)	/* ÀÑ‹àŠz */
DECLARE @numZJ_Kyakusu 		numeric(7,0)	/* ‘O”NÀÑ‹q” */
DECLARE @numZJ_Kingaku 		numeric(10,0)	/* ‘O”NÀÑ‹àŠz */
DECLARE @numJissekiDay            numeric(2,0)
DECLARE @numZennenDay           numeric(2,0)
DECLARE @numYosanDay             numeric(2,0)
DECLARE @numYoubikubun           numeric(1,0)
DECLARE @numTenpoCnt 		numeric(4,0)	/* w’è“X•ÜŒ” */
DECLARE @LoopCnt			numeric(1,0)  /*ƒ‹[ƒvƒJƒEƒ“ƒ^‚Q*/
/* WKÃ°ÌŞÙ“o˜^g—p */
DECLARE @numTenpoCd_WK 		numeric(4,0)	/* “X•ÜCD */
DECLARE @vcrTenpoNm_WK 		varchar(50)	/* “X•Ü–¼Ì */

/* ˆêƒe[ƒuƒ‹ì¬ */
CREATE TABLE #YOSAN_Tbl(
   ”„ã“ú		varchar(10)
   ,Šé‹ÆCD                numeric(10,0)
   ,“X•ÜCD		numeric(5,0)
   ,—j“ú‹æ•ª		numeric(1,0)
   ,—\Z‹q”  		numeric(7,0)
   ,—\Z‹àŠz		numeric(10,0)
)

CREATE TABLE #JISSEKI_Tbl(
    Šé‹Æ–¼Ì  		varchar(50)
   ,“X•ÜCD		numeric(5,0)
   ,“X•Ü–¼Ì  		varchar(50)
   ,—j“ú‹æ•ª		numeric(1,0)
   ,—\Z‹q”  		numeric(7,0)
   ,—\Z‹àŠz		numeric(10,0)
   ,—\Z‰c‹Æ“ú”      numeric(2,0)
   ,ÀÑ‹q”		numeric(7,0)
   ,ÀÑ‹àŠz		numeric(10,0)
   ,ÀÑ‰c‹Æ“ú”      numeric(2,0)
   ,‘O”NÀÑ‹q”	numeric(7,0)
   ,‘O”NÀÑ‹àŠz	numeric(10,0)
   ,‘O”N‰c‹Æ“ú”      numeric(2,0)
)
CREATE TABLE #HolidayAVG_Tbl(
    “X•ÜCD		numeric(5,0)
   ,“X•Ü–¼Ì  		varchar(50)
   ,‹x“ú‹æ•ª		numeric(1,0)
   ,—\Z‹q”  		numeric(7,0)
   ,—\Z‹àŠz		numeric(10,0)
   ,—\Z‰c‹Æ“ú”      numeric(2,0)
   ,ÀÑ‹q”		numeric(7,0)
   ,ÀÑ‹àŠz		numeric(10,0)
   ,ÀÑ‰c‹Æ“ú”      numeric(2,0)
   ,‘O”NÀÑ‹q”	numeric(7,0)
   ,‘O”NÀÑ‹àŠz	numeric(10,0)
   ,‘O”N‰c‹Æ“ú”      numeric(2,0)
)
/*------------------------------------------------------------------------*/
/* WHERE‹åì¬                                                                                                         */
/*------------------------------------------------------------------------*/
SET @agstrWHERE = ' WHERE (A_“ú•Ê”„ãF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +
				  	    ' AND (A_“ú•Ê”„ãF.”„ã“ú>=' + '''' + @vcrTaisyobi_From  + '''' + 
				        ' and A_“ú•Ê”„ãF.”„ã“ú<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 
SET @agstrWHERE_ZEN = ' WHERE (A_“ú•Ê”„ãF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +
					    ' AND (A_“ú•Ê”„ãF.”„ã“ú>=' + '''' + @vcrTaisyobiZen_From  + '''' + 
				        ' and A_“ú•Ê”„ãF.”„ã“ú<=' + '''' + @vcrTaisyobiZen_To  + '''' + ')' 
SET @agstrWHERE_YOSAN = ' WHERE (A_“ú•Ê”„ã—\ZF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +    
 				  	    ' AND (A_“ú•Ê”„ã—\ZF.”„ã“ú>=' + '''' + @vcrTaisyobi_From  + '''' + 
				        ' and A_“ú•Ê”„ã—\ZF.”„ã“ú<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 

IF @TenpoCdData <> 'NOSELECT'
BEGIN
	SET @intIdx = 0
	SET @intStart = 1
	SET @numTenpoCnt = CONVERT(numeric,LEN(@TenpoCdData)/4) 
	SET @numTenpoCd_SQL=SUBSTRING(@TenpoCdData,@intStart,4)			 /* “X•ÜCDæ“¾ */
	
	SET @agstrWHERE = @agstrWHERE + ' AND (A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
	SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ' AND (A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
	SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ' AND (A_“ú•Ê”„ã—\ZF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)

	SET @intIdx = @intIdx + 1
	SET @intStart =  @intStart + 4
	
	WHILE @intIdx < @numTenpoCnt
	BEGIN
		SET @numTenpoCd_SQL=SUBSTRING(@TenpoCdData,@intStart,4)		 /* “X•ÜCDæ“¾ */

		SET @agstrWHERE = @agstrWHERE + ' or A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
		SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ' or A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
		SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ' or A_“ú•Ê”„ã—\ZF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)

		SET	@intIdx = @intIdx + 1
		SET @intStart = @intStart + 4
	END
	SET @agstrWHERE = @agstrWHERE + ') '
	SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ') '
	SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ') '

END

/*------------------------------------------------------------------------*/
/* 	    @         ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„—\ZF‚Ìî•ñ‚ğ“o˜^                                               */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #YOSAN_Tbl(' +
				  ' ”„ã“ú,Šé‹ÆCD,“X•ÜCD,—j“ú‹æ•ª,—\Z‹q”,—\Z‹àŠz)' + 
				  ' SELECT A_“ú•Ê”„ã—\ZF.”„ã“ú,A_“ú•Ê”„ã—\ZF.Šé‹ÆCD,A_“ú•Ê”„ã—\ZF.“X•ÜCD' + 
				  ',DATEPART(weekday,A_“ú•Ê”„ã—\ZF.”„ã“ú)' + 
				  ',A_“ú•Ê”„ã—\ZF.‹q”,A_“ú•Ê”„ã—\ZF.‹àŠz ' + 
				  ' FROM A_“ú•Ê”„ã—\ZF ' + 
				  @agstrWHERE_YOSAN 
		

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 111

/*------------------------------------------------------------------------*/
/*    @ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„ãFAA_“ú•Ê”„ã—\ZF‚Ìî•ñ‚ğ“o˜^                                       */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #JISSEKI_Tbl(' +
				  'Šé‹Æ–¼Ì,“X•ÜCD,“X•Ü–¼Ì,—j“ú‹æ•ª,—\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú”' + 
				  ') ' + 
				  'SELECT M_Šé‹Æ.Šé‹Æ—ªÌ,a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.—j“ú‹æ•ª' + 
				  ',sum(a.—\Z‹q”) as —\Z‹q”, sum(a.—\Z‹àŠz) as —\Z‹àŠz,sum(a.—\Z“ú”) as —\Z‰c‹Æ“ú”' + 
				  ', sum(a.ÀÑ‹q”) as ÀÑ‹q”, sum(a.ÀÑ‹àŠz) as ÀÑ‹àŠz,sum(a.ÀÑ“ú”) as ÀÑ‰c‹Æ“ú” ' + 
				  ', sum(a.‘O”N‹q”) as ‘O”N‹q”, sum(a.‘O”N‹àŠz) as ‘O”N‹àŠz,sum(a.‘O”N“ú”) as ‘O”N‰c‹Æ“ú” ' + 
				  'FROM (' + 
				  'SELECT A_“ú•Ê”„ãF.”„ã“ú,A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD' + 
				  ',A_“ú•Ê”„ãF.—j“ú‹æ•ª,0 as —\Z‹q”,0 as —\Z‹àŠz' + 
				  ',A_“ú•Ê”„ãF.‹q” as ÀÑ‹q”,A_“ú•Ê”„ãF.ƒ”„ã as ÀÑ‹àŠz' + 			
	 			  ',0 as ‘O”N‹q”,0 as ‘O”N‹àŠz,0 as —\Z“ú”,1 as ÀÑ“ú”,0 as ‘O”N“ú” ' + 
				  'FROM A_“ú•Ê”„ãF ' +   
				  @agstrWHERE + 
				  ' union ' + 
				  'SELECT #YOSAN_Tbl.”„ã“ú,#YOSAN_Tbl.Šé‹ÆCD,#YOSAN_Tbl.“X•ÜCD as “X•ÜCD' + 
				  ',#YOSAN_Tbl.—j“ú‹æ•ª as —j“ú‹æ•ª' + 
				  ',#YOSAN_Tbl.—\Z‹q” as —\Z‹q”, #YOSAN_Tbl.—\Z‹àŠz as —\Z‹àŠz' + 
				  ',0 as ÀÑ‹q”,0 as ÀÑ‹àŠz ' + 
				  ',0 as ‘O”N‹q”,0 as ‘O”N‹àŠz,1 as —\Z“ú”,0 as ÀÑ“ú”,0 as ‘O”N“ú” ' + 
				  'FROM #YOSAN_Tbl ' + 
				  'union ' + 
				  'SELECT A_“ú•Ê”„ãF.”„ã“ú,A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD' + 
				  ',A_“ú•Ê”„ãF.—j“ú‹æ•ª as —j“ú‹æ•ª' + 
				  ',0 as —\Z‹q”, 0 as —\Z‹àŠz' + 
				  ',0 as ÀÑ‹q”,0 as ÀÑ‹àŠz' + 
				  ',A_“ú•Ê”„ãF.‹q” as ‘O”N‹q”,A_“ú•Ê”„ãF.ƒ”„ã as ‘O”N‹àŠz,0 as —\Z“ú”,0 as ÀÑ“ú”,1 as ‘O”N“ú” ' + 
				  'FROM A_“ú•Ê”„ãF ' +   
				  @agstrWHERE_ZEN + 
				  ') as a,M_“X•Ü,M_Šé‹Æ ' + 
				  'WHERE M_“X•Ü.Šé‹ÆCD = a.Šé‹ÆCD and M_“X•Ü.“X•ÜCD = a.“X•ÜCD ' + 
				  'AND M_Šé‹Æ.Šé‹ÆCD = a.Šé‹ÆCD ' + 
				  'group by M_Šé‹Æ.Šé‹Æ—ªÌ,a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.—j“ú‹æ•ª '

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 112
/*------------------------------------------------------------------------*/
/*                WKƒe[ƒuƒ‹ƒNƒŠƒA	                                                                               */
/*------------------------------------------------------------------------*/
/*SET @intError = 0
DELETE FROM WA_—j“ú•Ê—\ZÀÑ•\ 
SET @intError = @@error 
IF @intError <> 0 RETURN 113*/
/*------------------------------------------------------------------------*/
/*                WKƒe[ƒuƒ‹‚É—j“ú‹æ•ª(1-7)‚ğƒfƒtƒHƒ‹ƒg‚ÅŠi”[                                                */
/*------------------------------------------------------------------------*/
DECLARE csrTenpo CURSOR FOR
SELECT 
	“X•ÜCD
FROM 
	#JISSEKI_Tbl
GROUP BY
	“X•ÜCD
ORDER BY 
	“X•ÜCD

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrTenpo

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrTenpo INTO
@numTenpoCd
	
	/* Œ”•ªŒJ‚è•Ô‚· */
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		SET @LoopCnt = 1
		WHILE @LoopCnt <  8
		BEGIN
			SET @intError = 0
			INSERT INTO WA_—j“ú•Ê—\ZÀÑ•\ (SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,—j“ú‹æ•ª,
								  —\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”,
								  ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”,
								  ‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú”,‹x“úÌ×¸Ş)
			VALUES(@SessionID,@SakuseiYMD,@KigyoCd,@numTenpoCd,'0',@LoopCnt,0,0,0,0,0,0,0,0,0,0)
			SET @intError = @@error 
			IF @intError <> 0 RETURN 114
			SET @LoopCnt = @LoopCnt + 1
		END 
		SET @LoopCnt = 0
		WHILE @LoopCnt <  CASE WHEN @BHolidayFlg=0 THEN 3 ELSE 4 END
		BEGIN
			SET @intError = 0
			INSERT INTO WA_—j“ú•Ê—\ZÀÑ•\ (SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,—j“ú‹æ•ª,
								  —\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”,
								  ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”,
								  ‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú”,‹x“úÌ×¸Ş,‡ˆÊ)
			VALUES(@SessionID,@SakuseiYMD,@KigyoCd,@numTenpoCd,'0',CASE WHEN @LoopCnt=3 THEN 9 ELSE @LoopCnt END,0,0,0,0,0,0,0,0,0,1,@LoopCnt)
			SET @intError = @@error 
			IF @intError <> 0 RETURN 115
			SET @LoopCnt = @LoopCnt + 1
		END 
		/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
		FETCH NEXT FROM csrTenpo INTO
		@numTenpoCd
	END


/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */
Close csrTenpo
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrTenpo
/*------------------------------------------------------------------------*/
/* 	    @            WKÃ°ÌŞÙ‚Öˆêƒe[ƒuƒ‹‚Ìî•ñ‚ğ“o˜^                                                  */
/*------------------------------------------------------------------------*/
DECLARE csrYojitsu CURSOR FOR
SELECT 
	Šé‹Æ–¼Ì,“X•ÜCD,“X•Ü–¼Ì,—j“ú‹æ•ª
  	,—\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”
   	,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”
   	,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú” 
FROM 
	#JISSEKI_Tbl
ORDER BY 
	“X•ÜCD,—j“ú‹æ•ª

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrYojitsu

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrYojitsu INTO
   @vcrKigyoNm,@numTenpoCd,@vcrTenpoNm,@numYoubikubun
   ,@numY_Kyakusu,@numY_Kingaku,@numYosanDay
   ,@numJ_Kyakusu,@numJ_Kingaku,@numJissekiDay
   ,@numZJ_Kyakusu,@numZJ_Kingaku,@numZennenDay



/* Œ”•ªŒJ‚è•Ô‚· */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_—j“ú•Ê—\ZÀÑ•\
	SET 
	   Šé‹Æ–¼Ì = @vcrKigyoNm
	   ,“X•Ü–¼Ì = @vcrTenpoNm
	   ,—\Z‹q” = @numY_Kyakusu
	   ,—\Z‹àŠz = @numY_Kingaku
	   ,—\Z‰c‹Æ“ú” = @numYosanDay
   	   ,ÀÑ‹q” = @numJ_Kyakusu
           ,ÀÑ‹àŠz = @numJ_Kingaku
	 ,ÀÑ‰c‹Æ“ú” = @numJissekiDay
           ,‘O”NÀÑ‹q” = @numZJ_Kyakusu
           ,‘O”NÀÑ‹àŠz = @numZJ_Kingaku
	 ,‘O”N‰c‹Æ“ú” = @numZennenDay
	WHERE
		SESSIONID = @SessionID
	  	and ì¬“ú = @SakuseiYMD
		and Šé‹ÆCD = @KigyoCd		
		and “X•ÜCD = @numTenpoCd
		and —j“ú‹æ•ª = @numYoubikubun 
		and ‹x“úÌ×¸Ş = 0
	SET @intError = @@error 
	IF @intError <> 0 RETURN 116
	
	SET @intError = 0
	UPDATE 
		WA_—j“ú•Ê—\ZÀÑ•\
	SET 
	   “X•Ü–¼Ì = @vcrTenpoNm
	WHERE
		SESSIONID = @SessionID
	  	and ì¬“ú = @SakuseiYMD
		and Šé‹ÆCD = @KigyoCd		
		and “X•ÜCD = @numTenpoCd
	
	/* ‘ÎÛŠúŠÔAŠé‹Æ–¼ÌAo—Í‡ */
	SET @intError = 0
	UPDATE 
		WA_—j“ú•Ê—\ZÀÑ•\
	SET 
	   Šé‹Æ–¼Ì = @vcrKigyoNm
	   ,‘ÎÛŠúŠÔ = @TaisyoKikan
	   ,o—Í‡ = @SortNm
	WHERE
		SESSIONID = @SessionID
	  	and ì¬“ú = @SakuseiYMD
		and Šé‹ÆCD = @KigyoCd

	SET @intError = @@error 
	IF @intError <> 0 RETURN 117
	
	/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
	FETCH NEXT FROM csrYojitsu INTO
	   @vcrKigyoNm,@numTenpoCd,@vcrTenpoNm,@numYoubikubun
	   ,@numY_Kyakusu,@numY_Kingaku,@numYosanDay
	   ,@numJ_Kyakusu,@numJ_Kingaku,@numJissekiDay
	   ,@numZJ_Kyakusu,@numZJ_Kingaku,@numZennenDay
	
END

/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */

Close csrYojitsu
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrYojitsu

/*------------------------------------------------------------------------*/
/* 	                       WKÃ°ÌŞÙ•½‹Ï‚Ìî•ñ‚ğ“o˜^                        */
/*------------------------------------------------------------------------*/
SET @intError = 0
INSERT INTO 
	WA_—j“ú•Ê—\ZÀÑ•\(
		SESSIONID,ì¬“ú,Šé‹ÆCD,Šé‹Æ–¼Ì,“X•ÜCD,“X•Ü–¼Ì,‘ÎÛŠúŠÔ,o—Í‡,‹x“úÌ×¸Ş,—j“ú‹æ•ª,‡ˆÊ
		,—\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú”)
SELECT
	SESSIONID,ì¬“ú,Šé‹ÆCD,Šé‹Æ–¼Ì,“X•ÜCD,“X•Ü–¼Ì,‘ÎÛŠúŠÔ,o—Í‡,0,8,1
	,sum(—\Z‹q”),sum(—\Z‹àŠz),sum(—\Z‰c‹Æ“ú”),sum(ÀÑ‹q”),sum(ÀÑ‹àŠz),sum(ÀÑ‰c‹Æ“ú”)
	,sum(‘O”NÀÑ‹q”),sum(‘O”NÀÑ‹àŠz),sum(‘O”N‰c‹Æ“ú”)
FROM
	WA_—j“ú•Ê—\ZÀÑ•\
WHERE 
		SESSIONID = @SessionID
  	and ì¬“ú = @SakuseiYMD
GROUP BY 
	SESSIONID,ì¬“ú,Šé‹ÆCD,Šé‹Æ–¼Ì,“X•ÜCD,“X•Ü–¼Ì,‘ÎÛŠúŠÔ,o—Í‡

SET @intError = @@error 
IF @intError <> 0 RETURN 120

/*------------------------------------------------------------------------*/
/*    @ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„ãFAA_“ú•Ê”„ã—\ZF‚Ìî•ñ(‹x“ú‹æ•ª•Ê)‚ğ“o˜^                                       */
/*------------------------------------------------------------------------*/

/* JOIN‹å(‹x‘O“úæ“¾)ì¬ */
SET @agstrJOIN_BHOLIDAY = ' LEFT JOIN (SELECT CONVERT(varchar,DATEPART(yyyy,Dateadd(day,-1,”NŒ“ú))) + ''/''' +
							' + right(''00'' + CONVERT(varchar,DATEPART(mm,Dateadd(day,-1,”NŒ“ú))),2)' +
							' + ''/'' + right(''00'' + CONVERT(varchar,DATEPART(dd,Dateadd(day,-1,”NŒ“ú))),2) as ‹x‘O“ú FROM M_jÕ“ú) M_‹x‘O“ú'

SET @agstrQuery = 'INSERT INTO #HolidayAVG_Tbl(' +
				  '“X•ÜCD,“X•Ü–¼Ì,‹x“ú‹æ•ª,—\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú”' + 
				  ') ' + 
				  'SELECT a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.‹x“ú‹æ•ª' + 
				  ',sum(a.—\Z‹q”) as —\Z‹q”, sum(a.—\Z‹àŠz) as —\Z‹àŠz,sum(a.—\Z“ú”) as —\Z‰c‹Æ“ú”' + 
				  ', sum(a.ÀÑ‹q”) as ÀÑ‹q”, sum(a.ÀÑ‹àŠz) as ÀÑ‹àŠz,sum(a.ÀÑ“ú”) as ÀÑ‰c‹Æ“ú” ' + 
				  ', sum(a.‘O”N‹q”) as ‘O”N‹q”, sum(a.‘O”N‹àŠz) as ‘O”N‹àŠz,sum(a.‘O”N“ú”) as ‘O”N‰c‹Æ“ú” ' + 
				  'FROM (' + 
				  'SELECT A_“ú•Ê”„ãF.”„ã“ú,A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD'
IF @BHolidayFlg = 0
	SET @agstrQuery = @agstrQuery + 
				  ',A_“ú•Ê”„ãF.‹x“ú‹æ•ª as ‹x“ú‹æ•ª'
ELSE
	SET @agstrQuery = @agstrQuery + 
				  ',CASE WHEN A_“ú•Ê”„ãF.‹x“ú‹æ•ª=''2'' THEN ''2'' ELSE ' +
				  '(CASE WHEN A_“ú•Ê”„ãF.‹x“ú‹æ•ª=''1'' AND ISNULL(M_‹x‘O“ú.‹x‘O“ú,''0'')=''0'' THEN ''1'' ELSE ' +
				  '(CASE WHEN ISNULL(M_‹x‘O“ú.‹x‘O“ú,''0'')<>''0'' OR A_“ú•Ê”„ãF.—j“ú‹æ•ª=''6'' THEN ''9'' ELSE ''0'' END) END) END as ‹x“ú‹æ•ª '

SET @agstrQuery = @agstrQuery + 
				  ',0 as —\Z‹q”,0 as —\Z‹àŠz' + 
				  ',A_“ú•Ê”„ãF.‹q” as ÀÑ‹q”,A_“ú•Ê”„ãF.ƒ”„ã as ÀÑ‹àŠz' + 			
	 			  ',0 as ‘O”N‹q”,0 as ‘O”N‹àŠz,0 as —\Z“ú”,1 as ÀÑ“ú”,0 as ‘O”N“ú” ' + 
				  'FROM A_“ú•Ê”„ãF '
IF @BHolidayFlg = 0
	SET @agstrQuery = @agstrQuery
ELSE
	SET @agstrQuery = @agstrQuery + 
				  @agstrJOIN_BHOLIDAY +
				  ' ON A_“ú•Ê”„ãF.”„ã“ú = M_‹x‘O“ú.‹x‘O“ú'

SET @agstrQuery = @agstrQuery + 
				  @agstrWHERE + 
				  ' union ' + 
				  'select ' + 
				  ' A_“ú•Ê”„ã—\ZF.”„ã“ú,A_“ú•Ê”„ã—\ZF.Šé‹ÆCD,' +
				  'A_“ú•Ê”„ã—\ZF.“X•ÜCD,'
IF @BHolidayFlg = 0
	SET @agstrQuery = @agstrQuery + 
				  'case WHEN M_jÕ“ú.”NŒ“ú is null then CASE DATEPART(WEEKDAY,A_“ú•Ê”„ã—\ZF.”„ã“ú) WHEN  1 THEN 2 WHEN 7 THEN 1 ELSE 0 END ELSE 2 end as ‹x“ú‹æ•ª,' 
ELSE
	SET @agstrQuery = @agstrQuery + 
				  'CASE WHEN M_jÕ“ú.”NŒ“ú is not null OR DATEPART(weekday, A_“ú•Ê”„ã—\ZF.”„ã“ú)=''1'' THEN ''2'' ELSE ' +
				  '(CASE WHEN DATEPART(weekday, A_“ú•Ê”„ã—\ZF.”„ã“ú)=''7'' AND ISNULL(M_‹x‘O“ú.‹x‘O“ú,0)=''0'' THEN ''1'' ELSE ' +
				  '(CASE WHEN ISNULL(M_‹x‘O“ú.‹x‘O“ú,''0'')<>''0'' OR DATEPART(weekday, A_“ú•Ê”„ã—\ZF.”„ã“ú)=''6'' THEN ''9'' ELSE ''0'' END) END) END as ‹x“ú‹æ•ª, '
SET @agstrQuery = @agstrQuery + 
				  'A_“ú•Ê”„ã—\ZF.‹q” AS —\Z‹q”,' +
				  'A_“ú•Ê”„ã—\ZF.‹àŠz AS —\Z‹àŠz,' +
				  '0 as ÀÑ‹q”,0 as ÀÑ‹àŠz,' +
				  '0 as ‘O”N‹q”,0 as ‘O”N‹àŠz,1 as —\Z“ú”,0 as ÀÑ“ú”,0 as ‘O”N“ú” ' +
				  'from A_“ú•Ê”„ã—\ZF LEFT JOIN M_jÕ“ú ' +
				  'ON A_“ú•Ê”„ã—\Z‚e.”„ã“ú =  M_jÕ“ú.”NŒ“ú '
IF @BHolidayFlg = 0
	SET @agstrQuery = @agstrQuery
ELSE
	SET @agstrQuery = @agstrQuery + 
				  @agstrJOIN_BHOLIDAY +
				   ' ON A_“ú•Ê”„ã—\ZF.”„ã“ú = M_‹x‘O“ú.‹x‘O“ú '
SET @agstrQuery = @agstrQuery + 
				  @agstrWHERE_YOSAN +
				  'union ' + 
				  'SELECT  A_“ú•Ê”„ãF.”„ã“ú,A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD'
IF @BHolidayFlg = 0
	SET @agstrQuery = @agstrQuery + 
				  ',A_“ú•Ê”„ãF.‹x“ú‹æ•ª as ‹x“ú‹æ•ª'
ELSE
	SET @agstrQuery = @agstrQuery + 
				  ',CASE WHEN A_“ú•Ê”„ãF.‹x“ú‹æ•ª=''2'' THEN ''2'' ELSE ' +
				  '(CASE WHEN A_“ú•Ê”„ãF.‹x“ú‹æ•ª=''1'' AND ISNULL(M_‹x‘O“ú.‹x‘O“ú,''0'')=''0'' THEN ''1'' ELSE ' +
				  '(CASE WHEN ISNULL(M_‹x‘O“ú.‹x‘O“ú,''0'')<>''0'' OR A_“ú•Ê”„ãF.—j“ú‹æ•ª=''6'' THEN ''9'' ELSE ''0'' END) END) END as ‹x“ú‹æ•ª '
SET @agstrQuery = @agstrQuery + 
				  ',0 as —\Z‹q”, 0 as —\Z‹àŠz' + 
				  ',0 as ÀÑ‹q”,0 as ÀÑ‹àŠz' + 
				  ',A_“ú•Ê”„ãF.‹q” as ‘O”N‹q”,A_“ú•Ê”„ãF.ƒ”„ã as ‘O”N‹àŠz,0 as —\Z“ú”,0 as ÀÑ“ú”,1 as ‘O”N“ú” ' + 
				  'FROM A_“ú•Ê”„ãF '
IF @BHolidayFlg = 0
	SET @agstrQuery = @agstrQuery
ELSE
	SET @agstrQuery = @agstrQuery + 
				  @agstrJOIN_BHOLIDAY +
				  ' ON A_“ú•Ê”„ãF.”„ã“ú = M_‹x‘O“ú.‹x‘O“ú'
SET @agstrQuery = @agstrQuery + 
				  @agstrWHERE_ZEN + 
				  ') as a,M_“X•Ü ' + 
				  'WHERE M_“X•Ü.Šé‹ÆCD = a.Šé‹ÆCD and M_“X•Ü.“X•ÜCD = a.“X•ÜCD ' + 
				  'group by a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.‹x“ú‹æ•ª '

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 118
/*------------------------------------------------------------------------*/
/* 	    @            WKÃ°ÌŞÙ‚Öˆêƒe[ƒuƒ‹‚Ìî•ñ‚ğ“o˜^                                                  */
/*------------------------------------------------------------------------*/
DECLARE csrKyujitu CURSOR FOR
SELECT 
	“X•ÜCD,‹x“ú‹æ•ª
  	,—\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”
   	,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”
   	,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú” 
FROM 
	#HolidayAVG_Tbl
ORDER BY 
	“X•ÜCD,‹x“ú‹æ•ª

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrKyujitu

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrKyujitu INTO
   @numTenpoCd,@numYoubikubun
   ,@numY_Kyakusu,@numY_Kingaku,@numYosanDay
   ,@numJ_Kyakusu,@numJ_Kingaku,@numJissekiDay
   ,@numZJ_Kyakusu,@numZJ_Kingaku,@numZennenDay



/* Œ”•ªŒJ‚è•Ô‚· */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_—j“ú•Ê—\ZÀÑ•\
	SET 
	   —\Z‹q” = @numY_Kyakusu
	   ,—\Z‹àŠz = @numY_Kingaku
	   ,—\Z‰c‹Æ“ú” = @numYosanDay
   	   ,ÀÑ‹q” = @numJ_Kyakusu
           ,ÀÑ‹àŠz = @numJ_Kingaku
	 ,ÀÑ‰c‹Æ“ú” = @numJissekiDay
           ,‘O”NÀÑ‹q” = @numZJ_Kyakusu
           ,‘O”NÀÑ‹àŠz = @numZJ_Kingaku
	 ,‘O”N‰c‹Æ“ú” = @numZennenDay
	WHERE
		SESSIONID = @SessionID
	  	and ì¬“ú = @SakuseiYMD
		and Šé‹ÆCD = @KigyoCd		
		and “X•ÜCD = @numTenpoCd
		and —j“ú‹æ•ª = @numYoubikubun 
		and ‹x“úÌ×¸Ş = 1

	SET @intError = @@error 
	IF @intError <> 0 RETURN 119

	/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
	FETCH NEXT FROM csrKyujitu INTO
	    @numTenpoCd,@numYoubikubun
	   ,@numY_Kyakusu,@numY_Kingaku,@numYosanDay
	   ,@numJ_Kyakusu,@numJ_Kingaku,@numJissekiDay
	   ,@numZJ_Kyakusu,@numZJ_Kingaku,@numZennenDay
	
END

/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */

Close csrKyujitu
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrKyujitu

/*------------------------------------------------------------------------*/
/* 	                 WKÃ°ÌŞÙ‚Ö‘‡Œv‚Ìî•ñ‚ğ“o˜^                          */
/*------------------------------------------------------------------------*/
IF @TenpoCdData = 'NOSELECT'
BEGIN
	SET @intError = 0
	INSERT INTO 
		WA_—j“ú•Ê—\ZÀÑ•\(
			SESSIONID,ì¬“ú,Šé‹ÆCD,Šé‹Æ–¼Ì,“X•ÜCD,“X•Ü–¼Ì,‘ÎÛŠúŠÔ,o—Í‡,‹x“úÌ×¸Ş,—j“ú‹æ•ª,‡ˆÊ
			,—\Z‹q”,—\Z‹àŠz,—\Z‰c‹Æ“ú”,ÀÑ‹q”,ÀÑ‹àŠz,ÀÑ‰c‹Æ“ú”,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz,‘O”N‰c‹Æ“ú”)
	SELECT
		SESSIONID,ì¬“ú,Šé‹ÆCD,Šé‹Æ–¼Ì,99999,'‘@‡@Œv',‘ÎÛŠúŠÔ,o—Í‡,‹x“úÌ×¸Ş,—j“ú‹æ•ª,‡ˆÊ
		,sum(—\Z‹q”),sum(—\Z‹àŠz),sum(—\Z‰c‹Æ“ú”),sum(ÀÑ‹q”),sum(ÀÑ‹àŠz),sum(ÀÑ‰c‹Æ“ú”)
		,sum(‘O”NÀÑ‹q”),sum(‘O”NÀÑ‹àŠz),sum(‘O”N‰c‹Æ“ú”)
	FROM
		WA_—j“ú•Ê—\ZÀÑ•\
	WHERE 
			SESSIONID = @SessionID
	  	and ì¬“ú = @SakuseiYMD
	GROUP BY 
		SESSIONID,ì¬“ú,Šé‹ÆCD,Šé‹Æ–¼Ì,‘ÎÛŠúŠÔ,o—Í‡,‹x“úÌ×¸Ş,—j“ú‹æ•ª,‡ˆÊ

	SET @intError = @@error 
	IF @intError <> 0 RETURN 121
END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

