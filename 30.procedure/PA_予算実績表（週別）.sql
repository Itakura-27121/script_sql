if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_T•Ê—\ZÀÑ•\]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_T•Ê—\ZÀÑ•\]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE PA_T•Ê—\ZÀÑ•\
	 @KigyoCd 				int					/* Šé‹ÆCD */
	,@vcrTaisyoYear  		varchar(4) 			/* ‘ÎÛ”N */
	,@vcrTaisyobi_From  	varchar(10) 		/* ‘ÎÛ“úFrom */
	,@vcrTaisyobi_To  		varchar(10)   		/* ‘ÎÛ“úTo */
	,@vcrTaisyobiZen_From  	varchar(10) 		/* ‘O”N‘ÎÛ“úFrom */
	,@vcrTaisyobiZen_To  	varchar(10)   		/* ‘O”N‘ÎÛ“úTo */
	,@TenpoCdData 			varchar(800)		/* ŠY“–“X•ÜCD (4)~Œ”•ª */
	,@SessionID 			varchar(20)			/* ¾¯¼®İID */
	,@SakuseiYMD 			varchar(19)			/* ì¬“ú */
AS

/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼		: PA_T•Ê—\ZÀÑ•\
//  ”Å”		: 001
//  ‹@”\ŠT—v	: T•Ê—\ZÀÑ•\—pWKÃ°ÌŞÙ‚Ìì¬
//  ˆø”		: 
//  –ß‚è’l		:
//  ”õl		:
//  XV—š—ğ@	: 2001/11/02 Rev1.0.0 by ’†–{
//  XV—š—ğ@	: 2002/03/29 Rev1.1.0 by ’†–{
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
DECLARE @intStart 			int				/* ŠJn•¶šˆÊ’u */
DECLARE @numTenpoCd_SQL 	numeric(4,0)    /* “X•ÜCD */ 

DECLARE @numTenpoCd 		numeric(4,0)	/* “X•ÜCD */
DECLARE @vcrTenpoNm 		varchar(50)		/* “X•Ü–¼Ì */
DECLARE @vcrSyuCd 			varchar(2)		/* TCD */
DECLARE @numY_Kyakusu 		numeric(7,0)	/* —\Z‹q” */
DECLARE @numY_Kingaku 		numeric(10,0)	/* —\Z‹àŠz */
DECLARE @numJ_Kyakusu 		numeric(7,0)	/* ÀÑ‹q” */
DECLARE @numJ_Kingaku 		numeric(10,0)	/* ÀÑ‹àŠz */
DECLARE @numZJ_Kyakusu 		numeric(7,0)	/* ‘O”NÀÑ‹q” */
DECLARE @numZJ_Kingaku 		numeric(10,0)	/* ‘O”NÀÑ‹àŠz */

DECLARE @numTenpoCnt 		numeric(4,0)	/* w’è“X•ÜŒ” */
DECLARE @vcrSyonichi  		varchar(10) 	/* T‰“ú */
DECLARE @vcrSyonichi_Zen  	varchar(10) 	/* ‘O”NT‰“ú */

/* WKÃ°ÌŞÙ“o˜^g—p */
DECLARE @numTenpoCd_WK 		numeric(4,0)	/* “X•ÜCD */
DECLARE @vcrTenpoNm_WK 		varchar(50)		/* “X•Ü–¼Ì */

/* ˆêƒe[ƒuƒ‹ì¬ */
CREATE TABLE #YOSAN_Tbl(
	Šé‹ÆCD			numeric(8,0)
   ,“X•ÜCD			numeric(5,0)
   ,“X•Ü–¼Ì  		varchar(50)
   ,”„ã“ú			varchar(10)
   ,TCD			varchar(6)
   ,T‰“ú			varchar(10)
   ,—\Z‹q”  		numeric(7,0)
   ,—\Z‹àŠz		numeric(10,0)
)

CREATE TABLE #JISSEKI_Tbl(
	“X•ÜCD			numeric(5,0)
   ,“X•Ü–¼Ì  		varchar(50)
   ,TCD			varchar(6)
   ,T‰“ú			varchar(10)
   ,—\Z‹q”  		numeric(7,0)
   ,—\Z‹àŠz		numeric(10,0)
   ,ÀÑ‹q”		numeric(7,0)
   ,ÀÑ‹àŠz		numeric(10,0)
   ,‘O”NT‰“ú		varchar(10)
   ,‘O”NÀÑ‹q”	numeric(7,0)
   ,‘O”NÀÑ‹àŠz	numeric(10,0)
)

/*------------------------------------------------------------------------*/
/* WHERE‹åì¬															  */
/*------------------------------------------------------------------------*/
SET @agstrWHERE = ' WHERE (A_“ú•Ê”„ãF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +    
 				  ' AND (A_“ú•Ê”„ãF.TCD>=' + '''' + @vcrTaisyoYear  + '01' + '''' + 
				  ' and A_“ú•Ê”„ãF.TCD<=' + '''' + @vcrTaisyoYear  + '54' + '''' + ')' 
SET @agstrWHERE_ZEN = ' WHERE (A_“ú•Ê”„ãF.Šé‹ÆCD=' + CONVERT(varchar,@KigyoCd) + ')' +    
 				  	  ' AND (A_“ú•Ê”„ãF.TCD>=' + '''' + CONVERT(varchar,CONVERT(numeric,@vcrTaisyoYear)-1)  + '01' + '''' + 
				      ' and A_“ú•Ê”„ãF.TCD<=' + '''' + CONVERT(varchar,CONVERT(numeric,@vcrTaisyoYear)-1)  + '54' + '''' + ')' 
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
/* 	    @         ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„—\ZF‚Ìî•ñ‚ğ“o˜^					  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #YOSAN_Tbl(' +
				  'Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,”„ã“ú,—\Z‹q”,—\Z‹àŠz)' + 
				  'SELECT A_“ú•Ê”„ã—\ZF.Šé‹ÆCD,A_“ú•Ê”„ã—\ZF.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì' + 
				  ',A_“ú•Ê”„ã—\ZF.”„ã“ú' + 
				  ',A_“ú•Ê”„ã—\ZF.‹q”,A_“ú•Ê”„ã—\ZF.‹àŠz ' + 
				  'FROM A_“ú•Ê”„ã—\ZF,M_“X•Ü ' + 
				  @agstrWHERE_YOSAN + 
				  'and M_“X•Ü.Šé‹ÆCD = A_“ú•Ê”„ã—\ZF.Šé‹ÆCD and M_“X•Ü.“X•ÜCD = A_“ú•Ê”„ã—\ZF.“X•ÜCD '  

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 111

/*------------------------------------------------------------------------*/
/* 	    @            ˆêÃ°ÌŞÙ‚ÖTCD‚ÆT‰“ú‚ğ“o˜^				  		  */
/*------------------------------------------------------------------------*/
SET @intIdx = 0
WHILE @intIdx < 54
BEGIN
	SET @vcrSyonichi = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,7*@intIdx,@vcrTaisyobi_From),120),'-','/'),1,10)
	SET @vcrSyuCd = RIGHT('00'+CONVERT(varchar,@intIdx+1),2) 			
	IF @vcrSyonichi <= @vcrTaisyobi_To 
	BEGIN
		SET @intError = 0
		UPDATE 
			#YOSAN_Tbl
		SET 
		    TCD = @vcrSyuCd
		WHERE 
			”„ã“ú >= @vcrSyonichi
	        and ”„ã“ú < SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,7,@vcrSyonichi),120),'-','/'),1,10)
		SET @intError = @@error 
		IF @intError <> 0 RETURN 111
	END
	SET	@intIdx = @intIdx + 1
END

/*------------------------------------------------------------------------*/
/* 	    @ˆêÃ°ÌŞÙ‚ÖA_“ú•Ê”„ãFAA_“ú•Ê”„ã—\ZF‚Ìî•ñ‚ğ“o˜^ 	 		  */
/*------------------------------------------------------------------------*/
SET @agstrQuery = 'INSERT INTO #JISSEKI_Tbl(' +
				  '“X•ÜCD,“X•Ü–¼Ì,TCD,T‰“ú,—\Z‹q”,—\Z‹àŠz,ÀÑ‹q”,ÀÑ‹àŠz,‘O”NT‰“ú,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz' + 
				  ') ' + 
				  'SELECT a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.TCD,min(a.”„ã“ú)' + 
				  ',sum(a.—\Z‹q”) as —\Z‹q”, sum(a.—\Z‹àŠz) as —\Z‹àŠz' + 
				  ', sum(a.ÀÑ‹q”) as ÀÑ‹q”, sum(a.ÀÑ‹àŠz) as ÀÑ‹àŠz' + 
				  ',min(a.‘O”N”„ã“ú), sum(a.‘O”N‹q”) as ‘O”N‹q”, sum(a.‘O”N‹àŠz) as ‘O”N‹àŠz ' + 
				  'FROM (' + 
				  'SELECT A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD' + 
				  ',' + '''' + '0' + '''' + ' as ”„ã“ú,Right(A_“ú•Ê”„ãF.TCD,2) as TCD' + 
				  ', 0 as —\Z‹q”, 0 as —\Z‹àŠz' + 
				  ',SUM(A_“ú•Ê”„ãF.‹q”) as ÀÑ‹q”,SUM(A_“ú•Ê”„ãF.ƒ”„ã) as ÀÑ‹àŠz' + 
				  ',' + '''' + '0' + '''' + ' as ‘O”N”„ã“ú,0 as ‘O”N‹q”,0 as ‘O”N‹àŠz ' + 
				  'FROM A_“ú•Ê”„ãF ' +   
				  @agstrWHERE + 
				  ' GROUP BY A_“ú•Ê”„ãF.Šé‹ÆCD,“X•ÜCD,TCD ' + 
				  'union ' + 
				  'SELECT #YOSAN_Tbl.Šé‹ÆCD,#YOSAN_Tbl.“X•ÜCD as “X•ÜCD' + 
				  ',#YOSAN_Tbl.”„ã“ú as ”„ã“ú,#YOSAN_Tbl.TCD as TCD' + 
				  ',#YOSAN_Tbl.—\Z‹q” as —\Z‹q”, #YOSAN_Tbl.—\Z‹àŠz as —\Z‹àŠz' + 
				  ',0 as ÀÑ‹q”,0 as ÀÑ‹àŠz' + 
				  ',' + '''' + '0' + '''' + ' as ‘O”N”„ã“ú,0 as ‘O”N‹q”,0 as ‘O”N‹àŠz ' + 
				  'FROM #YOSAN_Tbl ' + 
				  'union ' + 
				  'SELECT A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD as “X•ÜCD' + 
				  ',' + '''' + '0' + '''' + ' as ”„ã“ú,Right(A_“ú•Ê”„ãF.TCD,2) as TCD' + 
				  ', 0 as —\Z‹q”, 0 as —\Z‹àŠz' + 
				  ',0 as ÀÑ‹q”,0 as ÀÑ‹àŠz' + 
				  ',' + '''' + '0' + '''' + ' as ‘O”N”„ã“ú,SUM(A_“ú•Ê”„ãF.‹q”) as ‘O”N‹q”,SUM(A_“ú•Ê”„ãF.ƒ”„ã) as ‘O”N‹àŠz ' + 
				  'FROM A_“ú•Ê”„ãF ' +   
				  @agstrWHERE_ZEN + 
				  ' GROUP BY A_“ú•Ê”„ãF.Šé‹ÆCD,“X•ÜCD,TCD ' + 
				  ') as a,M_“X•Ü ' + 
				  'WHERE M_“X•Ü.Šé‹ÆCD = a.Šé‹ÆCD and M_“X•Ü.“X•ÜCD = a.“X•ÜCD ' + 
				  'group by a.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,a.TCD '

SET @intError = 0
EXEC(@agstrQuery) 
SET @intError = @@error 
IF @intError <> 0 RETURN 111

/*------------------------------------------------------------------------*/
/* 	    @         WKÃ°ÌŞÙ‚æ‚èŠY“–“X•Ü‚ğæ“¾ 	 		      			  */
/*------------------------------------------------------------------------*/
DECLARE csrTenpo CURSOR FOR
SELECT 
	“X•ÜCD,“X•Ü–¼Ì 
FROM 
	#JISSEKI_Tbl
GROUP BY 
	“X•ÜCD,“X•Ü–¼Ì
ORDER BY 
	“X•ÜCD,“X•Ü–¼Ì

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrTenpo

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrTenpo INTO
	@numTenpoCd_WK,@vcrTenpoNm_WK

/* Œ”•ªŒJ‚è•Ô‚· */
WHILE @@FETCH_STATUS <> -1
BEGIN
	/*------------------------------------------------------------------------*/
	/* 	    @         WKÃ°ÌŞÙ‚ÉTCDAT‰“úA‘O”NT‰“ú‚ğ“o˜^ 	 		      */
	/*------------------------------------------------------------------------*/
	SET @intIdx = 0
	WHILE @intIdx < 54
	BEGIN
		SET @vcrSyonichi = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,7*@intIdx,@vcrTaisyobi_From),120),'-','/'),1,10)
		SET @vcrSyonichi_Zen = SUBSTRING(REPLACE(CONVERT(varchar,DATEADD (Day,7*@intIdx,@vcrTaisyobiZen_From),120),'-','/'),1,10)
		SET @vcrSyuCd = RIGHT('00'+CONVERT(varchar,@intIdx+1),2) 			
		IF @vcrSyonichi <= @vcrTaisyobi_To 
		BEGIN
			SET @intError = 0
			INSERT INTO WA_T•Ê—\ZÀÑ•\( 
				SESSIONID,ì¬“ú,Šé‹ÆCD,“X•ÜCD,“X•Ü–¼Ì,TCD,T‰“ú,‘O”NT‰“ú
			   ,—\Z‹q”,—\Z‹àŠz,ÀÑ‹q”,ÀÑ‹àŠz,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz	
		    )VALUES( 
				@SessionID
			   ,@SakuseiYMD
			   ,@KigyoCd
			   ,CONVERT(varchar,@numTenpoCd_WK)
			   ,@vcrTenpoNm_WK		
	           ,@vcrSyuCd
			   ,right(@vcrSyonichi,5)
			   ,right(@vcrSyonichi_Zen,5)
			   ,0,0,0,0,0,0
			)		
			SET @intError = @@error 
			IF @intError <> 0 RETURN 111
		END
		SET	@intIdx = @intIdx + 1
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
/* 	    @            WKÃ°ÌŞÙ‚Öˆêƒe[ƒuƒ‹‚Ìî•ñ‚ğ“o˜^ 	 		      */
/*------------------------------------------------------------------------*/
DECLARE csrYojitsu CURSOR FOR
SELECT 
	“X•ÜCD,TCD
   ,—\Z‹q”,—\Z‹àŠz
   ,ÀÑ‹q”,ÀÑ‹àŠz
   ,‘O”NÀÑ‹q”,‘O”NÀÑ‹àŠz
FROM 
	#JISSEKI_Tbl
ORDER BY 
	“X•ÜCD,TCD

/* ƒJ[ƒ\ƒ‹‚ğŠJ‚­ */
OPEN csrYojitsu

/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
FETCH NEXT FROM csrYojitsu INTO
	@numTenpoCd,@vcrSyuCd
   ,@numY_Kyakusu,@numY_Kingaku
   ,@numJ_Kyakusu,@numJ_Kingaku
   ,@numZJ_Kyakusu,@numZJ_Kingaku

/* Œ”•ªŒJ‚è•Ô‚· */
WHILE @@FETCH_STATUS <> -1
BEGIN
	SET @intError = 0
	UPDATE 
		WA_T•Ê—\ZÀÑ•\
	SET 
   		—\Z‹q” = @numY_Kyakusu
	   ,—\Z‹àŠz = @numY_Kingaku
   	   ,ÀÑ‹q” = @numJ_Kyakusu
       ,ÀÑ‹àŠz = @numJ_Kingaku
       ,‘O”NÀÑ‹q” = @numZJ_Kyakusu
       ,‘O”NÀÑ‹àŠz = @numZJ_Kingaku
	WHERE
		SESSIONID = @SessionID
	    and ì¬“ú = @SakuseiYMD
		and Šé‹ÆCD = @KigyoCd
		and “X•ÜCD = @numTenpoCd 
		and TCD = @vcrSyuCd 
		
	SET @intError = @@error 
	IF @intError <> 0 RETURN 111

	/* ƒŒƒR[ƒhƒf[ƒ^‚Ì“Ç */
	FETCH NEXT FROM csrYojitsu INTO
		@numTenpoCd,@vcrSyuCd
	   ,@numY_Kyakusu,@numY_Kingaku
	   ,@numJ_Kyakusu,@numJ_Kingaku
	   ,@numZJ_Kyakusu,@numZJ_Kingaku
END

/* ƒJ[ƒ\ƒ‹‚ğ•Â‚¶‚é */
Close csrYojitsu
/* ƒJ[ƒ\ƒ‹‚ğíœ */
DEALLOCATE csrYojitsu






GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

