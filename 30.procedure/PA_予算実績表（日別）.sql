if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_“ú•Ê—\ZÀÑ•\]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_“ú•Ê—\ZÀÑ•\]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE       PROCEDURE PA_“ú•Ê—\ZÀÑ•\
	 @KigyoCd 				int					/* Šé‹ÆCD */
	,@vcrTaisyobi_From  	varchar(10) 		/* ‘ÎÛ“úFrom */
	,@vcrTaisyobi_To  		varchar(10)   		/* ‘ÎÛ“úTo */
	,@vcrTaisyobiZen_From  	varchar(10) 		/* ‘O”N‘ÎÛ“úFrom */
	,@vcrTaisyobiZen_To  	varchar(10)   		/* ‘O”N‘ÎÛ“úTo */
	,@vcrSyuCd  			varchar(2)   		/* ‘ÎÛŠúŠÔŠJn“ú‚ÌTCD */
	,@vcrSyuSyonichi_Next	varchar(10)   		/* ‘ÎÛŠúŠÔ‚Ì—‚”N‚ÌT‰“úi—ïãj  */
	,@numSyuYobi 			int					/* ‘ÎÛŠé‹Æ‚Ì‰—j“úiTn‚ßj */
	,@TenpoCdData 			varchar(800)		/* ŠY“–“X•ÜCD (4)~Œ”•ª */
	,@Uriage				int					/* ƒ”„ã‚©‘”„ã‚© */
	,@Day					int					/* “¯“ú‚©“¯—j“ú‚© */
	,@SessionID 			varchar(20)			/* ¾¯¼®İID */
	,@SakuseiYMD 			varchar(19)			/* ì¬“ú */
AS

/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼		: PA_“ú•Ê—\ZÀÑ•\
//  ”Å”		: 001
//  ‹@”\ŠT—v	: “ú•Ê—\ZÀÑ•\—pWKÃ°ÌŞÙ‚Ìì¬
//  ˆø”		: 
//  –ß‚è’l		:
//  ”õl		:
//  XV—š—ğ@	: 2001/11/12 Rev1.0.0 by ’†–{
//  XV—š—ğ@	: 2002/06/12 Rev1.1.0 “X•ÜÏ½À‚ÌŠJ“X“úE•Â“X“ú’Ç‰Á‘Î‰ by ‹{é
//  XV—š—ğ@	: 2002/09/27 Rev1.2.0 ‘O”NÀÑ‚ğ“¯T“¯—j“ú‚©‚ç‹ß—“ú•t“¯—j“ú‚É•ÏX •ŠJ“X“ú–¢‘Î‰ by ‹{é
//  XV—š—ğ@	: 2008/04/08 Rev1.3.0 ƒ”„ãE‘”„ã‘I‘ğ‘Î‰ by •PŒ´
//  XV—š—ğ@	: 2009/08/07 Rev1.4.0 “X•Ü”‚ª‘½‚¢ê‡ƒGƒ‰[‚ª”­¶‚·‚éƒoƒOC³ by —é–Ø
/ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ*/

SET NoCount ON

/*------------------*/
/*		’è‹`		*/
/*------------------*/
/* ‹¤’Ê•Ï” */
DECLARE @intError			int				/* ´×°º°ÄŞ */
DECLARE @R_value			int				/* –ß‚è’l */
DECLARE @agstrQuery 		nvarchar(4000)	/* SQL•¶ */
DECLARE @agstrSELECT 		nvarchar(4000)	/* SELECT‹å */
DECLARE @agstrWHERE 		nvarchar(4000)	/* WHERE‹å */
DECLARE @agstrWHERE_YOSAN 	nvarchar(4000)	/* WHERE‹å */
DECLARE @agstrWHERE_ZEN 	nvarchar(4000)	/* WHERE‹å */
DECLARE @intIdx 			int				/* ƒ‹[ƒvƒJƒEƒ“ƒ^ */
DECLARE @intIdx2 			int				/* ƒ‹[ƒvƒJƒEƒ“ƒ^ */
DECLARE @intStart 			int				/* ŠJn•¶šˆÊ’u */
DECLARE @numTenpoCd_SQL 	numeric(4,0)    /* “X•ÜCD */
DECLARE @agstrTenpoCsv 		nvarchar(4000)	/* “X•ÜCD(ƒJƒ“ƒ}‹æØ‚è) */

DECLARE @numTenpoCd 		numeric(4,0)	/* “X•ÜCD */
DECLARE @vcrTenpoNm 		varchar(50)		/* “X•Ü–¼Ì */
DECLARE @vcrSyuCd_WK 		varchar(2)		/* TCD */
DECLARE @numY_Kyakusu 		numeric(7,0)	/* —\Z‹q” */
DECLARE @numY_Kingaku 		numeric(10,0)	/* —\Z‹àŠz */
DECLARE @numJ_Kyakusu 		numeric(7,0)	/* ÀÑ‹q” */
DECLARE @numJ_Kingaku 		numeric(10,0)	/* ÀÑ‹àŠz */
DECLARE @numZJ_Kyakusu 		numeric(7,0)	/* ‘O”NÀÑ‹q” */
DECLARE @numZJ_Kingaku 		numeric(10,0)	/* ‘O”NÀÑ‹àŠz */

DECLARE @numTenpoCnt 		numeric(4,0)	/* w’è“X•ÜŒ” */
DECLARE @vcrUriDate  		varchar(10) 	/* ”„ã“ú */
DECLARE @vcrUriDate_Zen  	varchar(10) 	/* ‘O”N”„ã“ú */
DECLARE @numYobiKbn 		int				/* —j“ú‹æ•ª */

/* WKÃ°ÌŞÙ“o˜^g—p */
DECLARE @numTenpoCd_WK 		numeric(4,0)	/* “X•ÜCD */
DECLARE @vcrTenpoNm_WK 		varchar(50)		/* “X•Ü–¼Ì */
DECLARE @numDayCnt 			int				/* ‘ÎÛŠúŠÔ‚ª‰½“ú‚ ‚é‚© */

DECLARE @wkDate				varchar(30)		/* “ú•t‰ÁH—p */

CREATE TABLE #YOJITSU_Tbl(
	“X•ÜCD			numeric(5,0)
   ,“X•Ü–¼Ì  		varchar(50)
   ,”„ã“ú			varchar(10)
   ,—\Z‹q”  		numeric(7,0)
   ,—\Z‹àŠz		numeric(10,0)
   ,ÀÑ‹q”		numeric(7,0)
   ,ÀÑ‹àŠz		numeric(10,0)
)

CREATE TABLE #JITSU_ZEN_Tbl(
	“X•ÜCD			numeric(5,0)
   ,“X•Ü–¼Ì  		varchar(50)
   ,TCD			varchar(6)
   ,—j“ú‹æ•ª  		int
   ,‘O”N”„ã“ú		varchar(10)
   ,‘O”NÀÑ‹q”	numeric(7,0)
   ,‘O”NÀÑ‹àŠz	numeric(10,0)
)

/*------------------------------------------------------------------------*/
/* WHERE‹åì¬															  */
/*------------------------------------------------------------------------*/
SET @agstrWHERE = ' WHERE (A_“ú•Ê”„ãF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +    
   		  	      ' AND (A_“ú•Ê”„ãF.”„ã“ú>=' + '''' + @vcrTaisyobi_From  + '''' + 
				  ' AND A_“ú•Ê”„ãF.”„ã“ú<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 
SET @agstrWHERE_ZEN = ' WHERE (A_“ú•Ê”„ãF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +    
   		  	      	  ' AND (A_“ú•Ê”„ãF.”„ã“ú>=' + '''' + @vcrTaisyobiZen_From  + '''' + 
				  	  ' AND A_“ú•Ê”„ãF.”„ã“ú<=' + '''' + @vcrTaisyobiZen_To  + '''' + ')' 
SET @agstrWHERE_YOSAN = ' WHERE (A_“ú•Ê”„ã—\ZF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +    
 				  	    ' AND (A_“ú•Ê”„ã—\ZF.”„ã“ú>=' + '''' + @vcrTaisyobi_From  + '''' + 
				        ' AND A_“ú•Ê”„ã—\ZF.”„ã“ú<=' + '''' + @vcrTaisyobi_To  + '''' + ')' 

IF @TenpoCdData <> 'NOSELECT'
BEGIN
	SET @intIdx = 0
	SET @intStart = 1
	SET @numTenpoCnt = CONVERT(numeric,LEN(@TenpoCdData)/4) 
	
	SET @agstrTenpoCsv = SUBSTRING(@TenpoCdData,@intStart,4)
	
	--SET @numTenpoCd_SQL = SUBSTRING(@TenpoCdData,@intStart,4)			 /* “X•ÜCDæ“¾ */
	--SET @agstrWHERE = @agstrWHERE + ' AND (A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
	--SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ' AND (A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
	--SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ' AND (A_“ú•Ê”„ã—\ZF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)

	SET @intIdx = @intIdx + 1
	SET @intStart =  @intStart + 4
	
	WHILE @intIdx < @numTenpoCnt
	BEGIN
		SET @agstrTenpoCsv = @agstrTenpoCsv + ',' + SUBSTRING(@TenpoCdData,@intStart,4)
		
		--SET @numTenpoCd_SQL=SUBSTRING(@TenpoCdData,@intStart,4)		 /* “X•ÜCDæ“¾ */
		--SET @agstrWHERE = @agstrWHERE + ' or A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
		--SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ' or A_“ú•Ê”„ãF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)
		--SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ' or A_“ú•Ê”„ã—\ZF.“X•ÜCD =' + CONVERT(varchar,@numTenpoCd_SQL)

		SET	@intIdx = @intIdx + 1
		SET @intStart = @intStart + 4
	END
	
	SET @agstrWHERE = @agstrWHERE + ' AND A_“ú•Ê”„ãF.“X•ÜCD IN (' + @agstrTenpoCsv + ')'
	SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ' AND A_“ú•Ê”„ãF.“X•ÜCD IN (' + @agstrTenpoCsv + ')'
	SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ' AND A_“ú•Ê”„ã—\ZF.“X•ÜCD IN (' + @agstrTenpoCsv + ')'
	
	--SET @agstrWHERE = @agstrWHERE + ') '
	--SET @agstrWHERE_ZEN = @agstrWHERE_ZEN + ') '
	--SET @agstrWHERE_YOSAN = @agstrWHERE_YOSAN + ') '

END

/*------------------------------------------------------------------------*/
/* 	    @ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„ãFAA_“ú•Ê”„ã—\ZF‚Ìî•ñ‚ğ“o˜^ 	 		  */
/*------------------------------------------------------------------------*/
IF @Uriage = 0 
BEGIN	
	SET @agstrQuery = 'INSERT INTO #YOJITSU_Tbl(' +
				  '“X•ÜCD,“X•Ü–¼Ì,”„ã“ú,—\Z‹q”,—\Z‹àŠz,ÀÑ‹q”,ÀÑ‹àŠz' + 
				  ') ' + 
				  'SELECT a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.”„ã“ú' + 
				  ',sum(a.—\Z‹q”) as —\Z‹q”, sum(a.—\Z‹àŠz) as —\Z‹àŠz' + 
				  ', sum(a.ÀÑ‹q”) as ÀÑ‹q”, sum(a.ÀÑ‹àŠz) as ÀÑ‹àŠz ' + 
				  'FROM (' + 
				  'SELECT A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD' + 
				  ',A_“ú•Ê”„ãF.”„ã“ú' + 
				  ', 0 as —\Z‹q”, 0 as —\Z‹àŠz' + 
				  ',A_“ú•Ê”„ãF.‹q” as ÀÑ‹q”,A_“ú•Ê”„ãF.ƒ”„ã as ÀÑ‹àŠz ' + 
				  'FROM A_“ú•Ê”„ãF ' +
				  'inner join M_“X•Ü on ' +
				  'A_“ú•Ê”„ãF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD  ' +
				  'AND A_“ú•Ê”„ãF.“X•ÜCD = M_“X•Ü.“X•ÜCD ' +
				  @agstrWHERE + 
				  'union ' + 
				  'SELECT A_“ú•Ê”„ã—\ZF.Šé‹ÆCD,A_“ú•Ê”„ã—\ZF.“X•ÜCD' + 
				  ',A_“ú•Ê”„ã—\ZF.”„ã“ú' + 
				  ',A_“ú•Ê”„ã—\ZF.‹q” as —\Z‹q”,A_“ú•Ê”„ã—\ZF.‹àŠz as —\Z‹àŠz' + 
				  ',0 as ÀÑ‹q”,0 as ÀÑ‹àŠz ' + 
				  'FROM A_“ú•Ê”„ã—\ZF ' + 
				  'inner join M_“X•Ü on ' +
				  'A_“ú•Ê”„ã—\ZF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD  ' +
				  'AND A_“ú•Ê”„ã—\ZF.“X•ÜCD = M_“X•Ü.“X•ÜCD ' +
				  @agstrWHERE_YOSAN + 
				  ') as a,M_“X•Ü ' + 
				  'WHERE M_“X•Ü.Šé‹ÆCD = a.Šé‹ÆCD and M_“X•Ü.“X•ÜCD = a.“X•ÜCD ' + 
				  'group by a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.”„ã“ú '
				/* 'AND A_“ú•Ê”„ãF.”„ã“ú >= case when M_“X•Ü.ŠJ“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.ŠJ“X“ú end ' +
				  'AND A_“ú•Ê”„ãF.”„ã“ú <= case when M_“X•Ü.•Â“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.•Â“X“ú end ' +*/
END
ELSE
BEGIN
	SET @agstrQuery = 'INSERT INTO #YOJITSU_Tbl(' +
				  '“X•ÜCD,“X•Ü–¼Ì,”„ã“ú,—\Z‹q”,—\Z‹àŠz,ÀÑ‹q”,ÀÑ‹àŠz' + 
				  ') ' + 
				  'SELECT a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.”„ã“ú' + 
				  ',sum(a.—\Z‹q”) as —\Z‹q”, sum(a.—\Z‹àŠz) as —\Z‹àŠz' + 
				  ', sum(a.ÀÑ‹q”) as ÀÑ‹q”, sum(a.ÀÑ‹àŠz) as ÀÑ‹àŠz ' + 
				  'FROM (' + 
				  'SELECT A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD' + 
				  ',A_“ú•Ê”„ãF.”„ã“ú' + 
				  ', 0 as —\Z‹q”, 0 as —\Z‹àŠz' + 
				  ',A_“ú•Ê”„ãF.‹q” as ÀÑ‹q”,A_“ú•Ê”„ãF.‘”„ã as ÀÑ‹àŠz ' + 
				  'FROM A_“ú•Ê”„ãF ' +
				  'inner join M_“X•Ü on ' +
				  'A_“ú•Ê”„ãF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD  ' +
				  'AND A_“ú•Ê”„ãF.“X•ÜCD = M_“X•Ü.“X•ÜCD ' +
				  @agstrWHERE + 
				  'union ' + 
				  'SELECT A_“ú•Ê”„ã—\ZF.Šé‹ÆCD,A_“ú•Ê”„ã—\ZF.“X•ÜCD' + 
				  ',A_“ú•Ê”„ã—\ZF.”„ã“ú' + 
				  ',A_“ú•Ê”„ã—\ZF.‹q” as —\Z‹q”,A_“ú•Ê”„ã—\ZF.‹àŠz as —\Z‹àŠz' + 
				  ',0 as ÀÑ‹q”,0 as ÀÑ‹àŠz ' + 
				  'FROM A_“ú•Ê”„ã—\ZF ' + 
				  'inner join M_“X•Ü on ' +
				  'A_“ú•Ê”„ã—\ZF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD  ' +
				  'AND A_“ú•Ê”„ã—\ZF.“X•ÜCD = M_“X•Ü.“X•ÜCD ' +
				  @agstrWHERE_YOSAN + 
				  ') as a,M_“X•Ü ' + 
				  'WHERE M_“X•Ü.Šé‹ÆCD = a.Šé‹ÆCD and M_“X•Ü.“X•ÜCD = a.“X•ÜCD ' + 
				  'group by a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.”„ã“ú '
				/* 'AND A_“ú•Ê”„ãF.”„ã“ú >= case when M_“X•Ü.ŠJ“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.ŠJ“X“ú end ' +
				  'AND A_“ú•Ê”„ãF.”„ã“ú <= case when M_“X•Ü.•Â“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.•Â“X“ú end ' +*/
END
SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 111

/*------------------------------------------------------------------------*/
/* 	    @ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„ãF‚Ì‘O”Nî•ñ‚ğ“o˜^ 				 		  */
/*------------------------------------------------------------------------*/
IF @Uriage = 0 
BEGIN
	SET @agstrQuery = 'INSERT INTO #JITSU_ZEN_Tbl(' +
				  '“X•ÜCD,“X•Ü–¼Ì,TCD,—j“ú‹æ•ª,‘O”N”„ã“ú,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz' + 
				  ') ' + 
				  'SELECT A_“ú•Ê”„ãF.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì' + 
				  ',RIGHT(A_“ú•Ê”„ãF.TCD,2),A_“ú•Ê”„ãF.—j“ú‹æ•ª,A_“ú•Ê”„ãF.”„ã“ú' + 
				  ',A_“ú•Ê”„ãF.‹q”,A_“ú•Ê”„ãF.ƒ”„ã ' + 
				  'FROM A_“ú•Ê”„ãF ' +  
				  'inner join M_“X•Ü on ' +
				  'A_“ú•Ê”„ãF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD  ' +
				  'AND A_“ú•Ê”„ãF.“X•ÜCD = M_“X•Ü.“X•ÜCD ' +
				 @agstrWHERE_ZEN

				/* 'AND A_“ú•Ê”„ãF.”„ã“ú >= case when M_“X•Ü.ŠJ“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.ŠJ“X“ú end ' +
				  'AND A_“ú•Ê”„ãF.”„ã“ú <= case when M_“X•Ü.•Â“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.•Â“X“ú end ' +
				  @agstrWHERE_ZEN*/
END
ELSE
BEGIN
	SET @agstrQuery = 'INSERT INTO #JITSU_ZEN_Tbl(' +
				  '“X•ÜCD,“X•Ü–¼Ì,TCD,—j“ú‹æ•ª,‘O”N”„ã“ú,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz' + 
				  ') ' + 
				  'SELECT A_“ú•Ê”„ãF.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì' + 
				  ',RIGHT(A_“ú•Ê”„ãF.TCD,2),A_“ú•Ê”„ãF.—j“ú‹æ•ª,A_“ú•Ê”„ãF.”„ã“ú' + 
				  ',A_“ú•Ê”„ãF.‹q”,A_“ú•Ê”„ãF.‘”„ã ' + 
				  'FROM A_“ú•Ê”„ãF ' +  
				  'inner join M_“X•Ü on ' +
				  'A_“ú•Ê”„ãF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD  ' +
				  'AND A_“ú•Ê”„ãF.“X•ÜCD = M_“X•Ü.“X•ÜCD ' +
				 @agstrWHERE_ZEN

				/* 'AND A_“ú•Ê”„ãF.”„ã“ú >= case when M_“X•Ü.ŠJ“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.ŠJ“X“ú end ' +
				  'AND A_“ú•Ê”„ãF.”„ã“ú <= case when M_“X•Ü.•Â“X“ú is null then ' + '''' + substring('9999/99/99',1,10) + '''' + ' else M_“X•Ü.•Â“X“ú end ' +
				  @agstrWHERE_ZEN*/
END 				 
SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 111

/*------------------------------------------------------------------------*/
/* 	    @         WKÃ°ÌŞÙ‚æ‚èŠY“–“X•Ü‚ğæ“¾ 	 		      			  */
/*------------------------------------------------------------------------*/
DECLARE csrTenpo CURSOR FOR
SELECT a.“X•ÜCD,a.“X•Ü–¼Ì
FROM 
(SELECT 
	“X•ÜCD,“X•Ü–¼Ì 
FROM 
	#YOJITSU_Tbl
UNION
SELECT 
	“X•ÜCD,“X•Ü–¼Ì 
FROM 
	#JITSU_ZEN_Tbl
) as a
GROUP BY 
	a.“X•ÜCD,a.“X•Ü–¼Ì
ORDER BY 
	a.“X•ÜCD,a.“X•Ü–¼Ì

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrTenpo

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrTenpo INTO
	@numTenpoCd_WK,@vcrTenpoNm_WK

/* Œ”•ªŒJ‚è•Ô‚· */
WHILE @@FETCH_STATUS <> -1
BEGIN
	/*------------------------------------------------------------------------*/
	/* 	    @         WKÃ°ÌŞÙ‚É”„ã“úATCDA—j“ú‹æ•ª‚ğ“o˜^ 	 		      */
	/*------------------------------------------------------------------------*/
	SET @intIdx = 0
	SET @numDayCnt = DATEDIFF(d,@vcrTaisyobi_From,@vcrTaisyobi_To) + 1
	SET @vcrSyuCd_WK = @vcrSyuCd
	
	IF @numSyuYobi <= datepart(w,@vcrTaisyobi_From)
		SET @intIdx2 = datepart(w,@vcrTaisyobi_From) - @numSyuYobi
	ELSE
		SET @intIdx2 = 7- (@numSyuYobi-(datepart(w,@vcrTaisyobi_From)))

	WHILE @intIdx < @numDayCnt
	BEGIN
		IF @Day = 1
		BEGIN 
			SET @vcrUriDate = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,@intIdx,@vcrTaisyobi_From),120),'-','/'),1,10)
			SET @vcrUriDate_Zen = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,@intIdx,@vcrTaisyobiZen_From),120),'-','/'),1,10)
		END
		ELSE
		BEGIN
			SET @vcrUriDate = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,@intIdx,@vcrTaisyobi_From),120),'-','/'),1,10)
			SET @wkDate = LEFT(CONVERT(varchar,DATEADD("yyyy",-1,@vcrUriDate)),5)
			IF SUBSTRING(@wkDate,4,1) = ' '
				SET @vcrUriDate_Zen =LEFT(@wkDate,2) + '/0' + RIGHT(@wkDate,1)
			ELSE
				SET @vcrUriDate_Zen =LEFT(@wkDate,2) + '/' + RIGHT(@wkDate,2)
		END
		
		IF @intIdx2 = 7 
		BEGIN
			SET @intIdx2 = 0
			IF @vcrSyuSyonichi_Next = @vcrUriDate
				SET @vcrSyuCd_WK = '01' 
			ELSE
				SET @vcrSyuCd_WK = RIGHT('00'+CONVERT(varchar,CONVERT(numeric,@vcrSyuCd_WK)+1),2) 
		END

		SET @numYobiKbn = datepart(w,@vcrUriDate)		

		SET @intError = 0
		INSERT INTO WA_“ú•Ê—\ZÀÑ•\( 
			SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,”„ã“ú,TCD,—j“ú‹æ•ª
		   ,—\Z‹q”,—\Z‹àŠz,ÀÑ‹q”,ÀÑ‹àŠz,‘O”N”„ã“ú,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz	
	    )VALUES( 
			@SessionID
		   ,@SakuseiYMD
		   ,@KigyoCd
		   ,CONVERT(varchar,@numTenpoCd_WK)
		   ,@vcrTenpoNm_WK		
		   ,@vcrUriDate
           ,@vcrSyuCd_WK
		   ,CONVERT(varchar,@numYobiKbn)	
		   ,0,0,0,0
		   ,right(@vcrUriDate_Zen,5)
		   ,0,0
		)		
		SET @intError = @@error 
		IF @intError <> 0 RETURN 111

		SET	@intIdx = @intIdx + 1
		SET	@intIdx2 = @intIdx2 + 1
	END
	/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
	FETCH NEXT FROM csrTenpo INTO
		@numTenpoCd_WK,@vcrTenpoNm_WK
END

/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */
Close csrTenpo
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrTenpo

/*------------------------------------------------------------------------*/
/* 	    @            WKÃ°ÌŞÙ‚Ö—\ZAÀÑ‚Ìî•ñ‚ğ“o˜^ 		 		      */
/*------------------------------------------------------------------------*/
DECLARE csrYojitsu CURSOR FOR
SELECT
	“X•ÜCD,”„ã“ú
   ,—\Z‹q”,—\Z‹àŠz
   ,ÀÑ‹q”,ÀÑ‹àŠz
FROM 
	#YOJITSU_Tbl
ORDER BY 
	“X•ÜCD,”„ã“ú

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrYojitsu

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrYojitsu INTO
	@numTenpoCd,@vcrUriDate
   ,@numY_Kyakusu,@numY_Kingaku
   ,@numJ_Kyakusu,@numJ_Kingaku

/* Œ”•ªŒJ‚è•Ô‚· */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_“ú•Ê—\ZÀÑ•\
	SET 
   		—\Z‹q” = @numY_Kyakusu
	   ,—\Z‹àŠz = @numY_Kingaku
   	   ,ÀÑ‹q” = @numJ_Kyakusu
       ,ÀÑ‹àŠz = @numJ_Kingaku
	WHERE
		SESSIONID = @SessionID
	    and ì¬“ú = @SakuseiYMD
		and Šé‹ÆCD = @KigyoCd
		and “X•ÜCD = @numTenpoCd 
		and ”„ã“ú = @vcrUriDate 
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 111

	/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
	FETCH NEXT FROM csrYojitsu INTO
	@numTenpoCd,@vcrUriDate
   ,@numY_Kyakusu,@numY_Kingaku
   ,@numJ_Kyakusu,@numJ_Kingaku
END

/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */
Close csrYojitsu
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrYojitsu

/*------------------------------------------------------------------------*/
/* 	    @            WKÃ°ÌŞÙ‚Ö‘O”NÀÑ‚Ìî•ñ‚ğ“o˜^ 		 		      */
/*------------------------------------------------------------------------*/
DECLARE csrJitsu_Zen CURSOR FOR
SELECT
	“X•ÜCD,TCD,—j“ú‹æ•ª
   ,‘O”N”„ã“ú,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz
FROM 
	#JITSU_ZEN_Tbl
ORDER BY 
	“X•ÜCD,TCD,—j“ú‹æ•ª

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrJitsu_Zen

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrJitsu_Zen INTO
	@numTenpoCd,@vcrSyuCd_WK,@numYobiKbn
   ,@vcrUriDate_Zen,@numZJ_Kyakusu,@numZJ_Kingaku

/*‹ß—“ú•t“¯—j“ú‚É•ÏX‚·‚é‚½‚ßWHERE‹å‚Ìuand TCD = @vcrSyuCd_WK v‚ğuand ‘O”N”„ã“ú = right(@vcrUriDate_Zen,5)v‚É•ÏX*/
/* Œ”•ªŒJ‚è•Ô‚· */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	IF @Day = 0 
		UPDATE 
			WA_“ú•Ê—\ZÀÑ•\
		SET  
			‘O”NÀÑ‹q” = @numZJ_Kyakusu
   			,‘O”NÀÑ‹àŠz = @numZJ_Kingaku
		WHERE
			SESSIONID = @SessionID
			and ì¬“ú = @SakuseiYMD
			and Šé‹ÆCD = @KigyoCd
			and “X•ÜCD = @numTenpoCd 

			and ‘O”N”„ã“ú = right(@vcrUriDate_Zen,5)
	
	ELSE
		UPDATE 
			WA_“ú•Ê—\ZÀÑ•\
		SET  
			‘O”NÀÑ‹q” = @numZJ_Kyakusu
   			,‘O”NÀÑ‹àŠz = @numZJ_Kingaku
		WHERE
			SESSIONID = @SessionID
			and ì¬“ú = @SakuseiYMD
			and Šé‹ÆCD = @KigyoCd
			and “X•ÜCD = @numTenpoCd 
			and —j“ú‹æ•ª = @numYobiKbn 

			and ‘O”N”„ã“ú = right(@vcrUriDate_Zen,5)
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 111

	/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
	FETCH NEXT FROM csrJitsu_Zen INTO
		@numTenpoCd,@vcrSyuCd_WK,@numYobiKbn
	   ,@vcrUriDate_Zen,@numZJ_Kyakusu,@numZJ_Kingaku
END

/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */
Close csrJitsu_Zen
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrJitsu_Zen






GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO


