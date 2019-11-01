if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_d“üæŒ³’ ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_d“üæŒ³’ ]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE   PROCEDURE PK_d“üæŒ³’ 
	 @intKigyouCd int			/* Šé‹ÆCD */
	,@varSessionID varchar(20)		/* ¾¯¼®İ‚h‚c */
	,@varSysDate varchar(19)		/* ì¬“ú */
	,@intMeisaiFlg int			/* –¾×ƒtƒ‰ƒO y—L‚èF1  –³‚µF0z */
	,@varMeisaiData varchar(5000)	/* –¾×ƒf[ƒ^ */
	,@intMeisaiCnt int			/* –¾×ƒJƒEƒ“ƒg */	
	,@varDateF varchar(10)		/* d“ü“úFROM */
	,@varDateT varchar(10)		/* d“ü“úTO */

AS

/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼	: PK_d“üæŒ³’ 
//  ”Å”	: 001
//  ‹@”\ŠT—v	: d“ü“`•[Ex•¥“`•[Ì§²Ù‚©‚ç’ •[—pƒ[ƒN‚Éƒf[ƒ^‚ğ’Šo
//  ˆø”	: 	@intKigyouCd 	Šé‹ÆCD
			@varSessionID	¾¯¼®İ‚h‚c
			@varSysDate		ì¬“ú
			@intMeisaiFlg 		–¾×Ì×¸Ş
			@varMeisaiData 	–¾×ÃŞ°À
			@intMeisaiCnt 	–¾×¶³İÄ
			@varDateF 		d“ü“úFROM
			@varDateT 		d“ü“úTO
//  –ß‚è’l	:
//  ”õl	:
//  XV—š—ğ@: 2001/03/22 	Ver 001 by ‘å’J
//  XV—š—ğ@: 2001/04/02  	Ver 002 d“ü“`•[‚Ìƒf[ƒ^‚ÅŒ»‹à‚Í‘ÎÛŠO‚É•ÏX by R‘º
//  XV—š—ğ@: 2001/05/17 	Ver 003  WK‚É“X•ÜCD‚Æ“X•Ü–¼Ì‚ğ’Ç‰Á	 by ‘å’J
//  XV—š—ğ@: 2001/05/31 	Ver 004  d“ü‹æ•ª=2‚Å‹àŠz=0‚Ìƒf[ƒ^‚Í•\¦‚µ‚È‚¢‚æ‚¤‚É•ÏX	 by ‘å’J
//  XV—š—ğ@: 2001/11/08 	Ver 1.1.0  “`•[‹æ•ª=2‚Å“`•[‡Œv‹àŠz=0‚Ìƒf[ƒ^‚Í‚à•\¦‚·‚é‚æ‚¤‚É•ÏX	 by ‹{é
//  		@: 2002/06/21 	Ver 1.2.0  ‰È–Ú•Ê•\¦‘Î‰	 by ’†–{
//  		@: 2005/07/05 	Ver 5.7.5  Á”ïÅA“`•[‡ŒvƒoƒO‘Î‰	 by R‘º
//ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ*/


SET NoCount ON

/*------------------*/
/*       ’è‹`       	     */
/*------------------*/

DECLARE @intShiiresakiCd 	numeric(8,0)		/* d“üæCD */
DECLARE @varShimebi	varchar(10)		/* ’÷“ú */

DECLARE @numZandaka 	 numeric(10,0)	/* “–Œ”ƒŠ|c‚ */
DECLARE @varKaikakeshime varchar(10)		/* ”ƒŠ|’÷”NŒ“ú */
DECLARE @numShiire 	 numeric(10,0)	/* d“ü‹àŠz‡Œv */
DECLARE @numShiharai 	 numeric(10,0)	/* x•¥‹àŠz‡Œv */
DECLARE @intShireKbn 	 int			/* d“ü‹æ•ª */

DECLARE @varFromDay 	 varchar(10)		/* “ú•tFROM */
DECLARE @varShiireData 	 varchar(5000)	/* d“üƒf[ƒ^ */

DECLARE @cur_intShiirecd 	 int			/* d“üæCDiƒJ[ƒ\ƒ‹—pj */
DECLARE @cur_intShimebi 	 int			/* ’÷“úiƒJ[ƒ\ƒ‹—pj */

DECLARE @numIdx int				/* ƒ‹[ƒvƒJƒEƒ“ƒ^ */
DECLARE @numStart int				/* ŠJn•¶šˆÊ’u */
DECLARE @numChkCd1 int				/* ŠY“–ƒf[ƒ^ƒ`ƒFƒbƒN—pCD */
DECLARE @numChkCd2 int				/* ŠY“–ƒf[ƒ^ƒ`ƒFƒbƒN—pCD */



/*------------------*/
/*       ˆ—      	     */
/*------------------*/

IF (@varMeisaiData='0') 
	

	BEGIN

	/* d“üæƒf[ƒ^iƒJ[ƒ\ƒ‹j */
	DECLARE cursor_shiire
	CURSOR  FOR  
		SELECT 
			d“üæCD,’÷“ú
		FROM 	
			M_Šé‹Æd“üæ
		WHERE 
			Šé‹ÆCD=@intKigyouCd
		ORDER BY 
			d“üæCD		




		SET @varShiireData=''
		OPEN 	cursor_shiire

		FETCH NEXT FROM cursor_shiire  INTO @cur_intShiirecd,@cur_intShimebi

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
	
			SET @varShiireData = @varShiireData + right('00000000' + CONVERT(varchar,@cur_intShiirecd),8) + right('00' + CONVERT(varchar,@cur_intShimebi),2)
	
			FETCH NEXT FROM cursor_shiire  INTO @cur_intShiirecd,@cur_intShimebi
			
		END
	

		CLOSE cursor_shiire

		DEALLOCATE cursor_shiire
	
	END
	
ELSE

	SET @varShiireData =@varMeisaiData


SET @numIdx = 1
SET @numStart = 1
WHILE @numIdx <= @intMeisaiCnt
BEGIN
	
	

	SET @intShiiresakiCd=CONVERT(int,SUBSTRING(@varShiireData,@numStart,8))	/* d“üæCD */

	SET @varShimebi=SUBSTRING(@varShiireData,@numStart+8,2)				/* ’÷“ú */

	/* S_d“ü“`•[HF‘¶İÁª¯¸ */
	SET @numChkCd1 = NULL
	SELECT 
		@numChkCd1 = Šé‹ÆCD 
	FROM 
		S_d“ü“`•[HF 
	WHERE 
		Šé‹ÆCD = @intKigyouCd
	AND 	d“üæCD=@intShiiresakiCd
	AND	¸Zd“ü“ú>=@varDateF
	AND	¸Zd“ü“ú<=@varDateT
	AND x•¥‹æ•ª=0

	/* S_d“ü“`•[HF‘¶İÁª¯¸ */
	SET @numChkCd2 = NULL
	SELECT 
		@numChkCd2 = Šé‹ÆCD 
	FROM 
		K_x•¥“`•[HF 
	WHERE 
		Šé‹ÆCD = @intKigyouCd
	AND 	d“üæCD=@intShiiresakiCd
	AND	x•¥“ú>=@varDateF
	AND	x•¥“ú<=@varDateT



	
	IF @numChkCd1 IS NOT NULL or @numChkCd2 IS NOT NULL
	BEGIN		

	IF (@varShimebi < SUBSTRING(@varDateF,9,2)) 
	/* ‘O‰ñ’÷‚ ‚è */	
		SET @varShimebi=SUBSTRING(@varDateF,1,7) + '/' + @varShimebi
	ELSE
	
	/* ‘O‰ñ’÷‚È‚µ */
		SET @varShimebi=CONVERT(varchar,DATEPART("yyyy",DATEADD("m",-1,@varDateF))) + '/' + right('00' + CONVERT(varchar,DATEPART("m",DATEADD("m",-1,@varDateF))),2) + '/' + @varShimebi


	/* ”ƒŠ|’÷FÁª¯¸ */
	SET @varKaikakeshime = NULL
	SET @numZandaka = 0
	
	SELECT 
		@varKaikakeshime=”ƒŠ|’÷”NŒ“ú,
		@numZandaka = “–Œ”ƒŠ|c‚
	FROM 
		S_”ƒŠ|’÷F 
	WHERE 
		Šé‹ÆCD = @intKigyouCd
	   AND d“üæCD=@intShiiresakiCd
	   AND ”ƒŠ|’÷”NŒ“ú<=@varShimebi
	ORDER BY 
		”ƒŠ|’÷”NŒ“ú



	IF @varKaikakeshime IS NULL
	/* ’÷‚ß‚È‚µ */	
		BEGIN	
			SET @intShireKbn=4
			SET @varFromDay='0000/00/00'
		END

	ELSE IF (@varKaikakeshime=@varShimebi) 
	/* ‘O‰ñ’÷‚ß—L‚è */
		BEGIN
			SET @intShireKbn=3
			IF (right(@varKaikakeshime,2)='99') 
				BEGIN
					SET @varFromDay=left(@varKaikakeshime,8) + '01' 
					SET @varFromDay=DATEADD("m",1,@varFromDay)
					SET @varFromDay=CONVERT(varchar,DATEPART("yyyy",@varFromDay)) + '/' + right('00' + CONVERT(varchar,DATEPART("m",@varFromDay)),2) + '/' + right('00' + CONVERT(varchar,DATEPART("d",@varFromDay)),2)
				END
			ELSE
				BEGIN
					SET @varFromDay=DATEADD("d",1,@varKaikakeshime)
					SET @varFromDay=CONVERT(varchar,DATEPART("yyyy",@varFromDay)) + '/' + right('00' + CONVERT(varchar,DATEPART("m",@varFromDay)),2) + '/' + right('00' + CONVERT(varchar,DATEPART("d",@varFromDay)),2)
				END
		END
	ELSE
	/* ‘O‰ñ’÷‚ß–³‚µ */	
		BEGIN
			SET @intShireKbn=2
			IF (right(@varKaikakeshime,2)='99') 
				BEGIN
					SET @varFromDay=left(@varKaikakeshime,8) + '01' 
					SET @varFromDay=DATEADD("m",1,@varFromDay)
					SET @varFromDay=CONVERT(varchar,DATEPART("yyyy",@varFromDay)) + '/' + right('00' + CONVERT(varchar,DATEPART("m",@varFromDay)),2) + '/' + right('00' + CONVERT(varchar,DATEPART("d",@varFromDay)),2)
				END
			ELSE
				BEGIN
					SET @varFromDay=DATEADD("d",1,@varKaikakeshime)
					SET @varFromDay=CONVERT(varchar,DATEPART("yyyy",@varFromDay)) + '/' + right('00' + CONVERT(varchar,DATEPART("m",@varFromDay)),2) + '/' + right('00' + CONVERT(varchar,DATEPART("d",@varFromDay)),2)
				END


		END


	/* d“ü‹àŠz */	
	/*x•¥‹æ•ª‚ğğŒ‚É’Ç‰Á*/
	SET @numShiire=0
	SELECT
		@numShiire = SUM(CASE “`•[‹æ•ª WHEN 1 THEN -“`•[‡Œv‹àŠz-“`•[ŠOÅÁ”ïÅ‹àŠz ELSE “`•[‡Œv‹àŠz + “`•[ŠOÅÁ”ïÅ‹àŠz END)
	FROM 
		S_d“ü“`•[HF 
	WHERE 
		¸Zd“ü“ú >= @varFromDay
	   AND ¸Zd“ü“ú <   @varDateF
	   AND x•¥‹æ•ª=0
	GROUP BY 
		Šé‹ÆCD, d“üæCD
	HAVING 
		Šé‹ÆCD=@intKigyouCd 
	   AND d“üæCD=@intShiiresakiCd


	/* x•¥‹àŠz */	
	SET @numShiharai=0
	SELECT 
		@numShiharai = SUM(“`•[‡Œv‹àŠz)
	FROM 
		K_x•¥“`•[HF 
	WHERE 
		x•¥“ú >= @varFromDay
	   AND x•¥“ú <   @varDateF
	GROUP BY 
		Šé‹ÆCD, d“üæCD
	HAVING 
		Šé‹ÆCD=@intKigyouCd 
	   AND d“üæCD=@intShiiresakiCd


	SET @numZandaka=@numZandaka + @numShiire - @numShiharai 	
	/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Áic‚‹àŠzj */
	INSERT INTO WK_d“üæŒ³’  ( 
			Šé‹ÆCD, 
			SESSIONID,
			ì¬“ú,
			d“üæCD, 
			d“ü”NŒ“ú, 
			d“ü‹æ•ª, 
			“`•[”Ô†, 
			s”Ô†, 
			c‚‹àŠz )
		VALUES 
		         (@intKigyouCd, 
			@varSessionID,
 			@varSysDate,
			@intShiiresakiCd, 
			'0000/00/00' , 
			@intShireKbn , 
			0 , 
			0 , 
			@numZandaka)

	IF (@intMeisaiFlg=0)
	/* –¾×‚È‚µ */
		BEGIN
			/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Áid“ü“`•[j */
			INSERT INTO WK_d“üæŒ³’  ( 
					Šé‹ÆCD, 
					SESSIONID,
					ì¬“ú, 
					d“üæCD,
					‰È–ÚCD, 
					“X•ÜCD, 
					d“ü”NŒ“ú, 
					d“ü‹æ•ª, 
					“`•[”Ô†, 
					“`•[‹æ•ª, 
					s”Ô†, 	
					d“ü‹àŠz, 
					Á”ïÅŠz, 
					‡Œvd“ü‹àŠz )
			SELECT 
					S_d“ü“`•[HF.Šé‹ÆCD, 
					@varSessionID, 
					@varSysDate,
					S_d“ü“`•[HF.d“üæCD, 
					S_d“ü“`•[HF.‰È–ÚCD, 
					S_d“ü“`•[HF.“X•ÜCD, 
					S_d“ü“`•[HF.¸Zd“ü“ú, 
					0, 
					S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†, 
					CASE S_d“ü“`•[HF.“`•[‹æ•ª 
						WHEN 1 THEN '•Ô•i'
						WHEN 2 THEN '’[”'
					END,
					1,
					CASE S_d“ü“`•[HF.“`•[‹æ•ª 
						WHEN 1 THEN -(S_d“ü“`•[HF.“`•[‡Œv‹àŠz)
						ELSE S_d“ü“`•[HF.“`•[‡Œv‹àŠz
					END, 					
					CASE S_d“ü“`•[HF.“`•[‹æ•ª 
						WHEN 1 THEN -(S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz)
						ELSE S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz
					END,
					CASE S_d“ü“`•[HF.“`•[‹æ•ª 
						WHEN 1 THEN -[“`•[‡Œv‹àŠz]-[“`•[ŠOÅÁ”ïÅ‹àŠz]
						ELSE [“`•[‡Œv‹àŠz]+[“`•[ŠOÅÁ”ïÅ‹àŠz]
					END
			FROM 
					S_d“ü“`•[HF
			WHERE 
					S_d“ü“`•[HF.Šé‹ÆCD=@intKigyouCd 
				   AND S_d“ü“`•[HF.d“üæCD=@intShiiresakiCd
				   AND S_d“ü“`•[HF.¸Zd“ü“ú>=@varDateF
				   AND S_d“ü“`•[HF.¸Zd“ü“ú<=@varDateT
				   AND S_d“ü“`•[HF.x•¥‹æ•ª=0
				   AND ((S_d“ü“`•[HF.“`•[‹æ•ª=2) /* and S_d“ü“`•[HF.“`•[‡Œv‹àŠz<>0) */
				   OR    (S_d“ü“`•[HF.“`•[‹æ•ª<>2))


			/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Áix•¥“`•[j */
			INSERT INTO WK_d“üæŒ³’  ( 
					Šé‹ÆCD, 
					SESSIONID,
					ì¬“ú,
					d“üæCD, 
					d“ü”NŒ“ú, 
					d“ü‹æ•ª, 
					“`•[”Ô†,
					s”Ô†, 
					x•¥‹àŠz )
			SELECT 
					K_x•¥“`•[HF.Šé‹ÆCD, 
					@varSessionID, 
					@varSysDate,
					K_x•¥“`•[HF.d“üæCD, 
					K_x•¥“`•[HF.x•¥“ú, 
					1, 
					K_x•¥“`•[HF.“`•[”Ô†,
					2, 
					K_x•¥“`•[HF.“`•[‡Œv‹àŠz
			FROM
					K_x•¥“`•[HF
			WHERE 
					K_x•¥“`•[HF.Šé‹ÆCD=@intKigyouCd 
				   AND K_x•¥“`•[HF.d“üæCD=@intShiiresakiCd
				   AND K_x•¥“`•[HF.x•¥“ú>=@varDateF
				   AND K_x•¥“`•[HF.x•¥“ú<=@varDateT


 
		END
	ELSE
	/* –¾×‚ ‚è */
		BEGIN
	
			/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Áid“ü“`•[j */
			INSERT INTO WK_d“üæŒ³’  ( 
					Šé‹ÆCD, 
					SESSIONID, 
					ì¬“ú,
					d“üæCD, 
					‰È–ÚCD, 
					“X•ÜCD, 
					d“ü”NŒ“ú, 
					d“ü‹æ•ª, 
					“`•[”Ô†, 
					“`•[‹æ•ª, 
					s”Ô†, 
					¤•i”Ô†, 
					¤•i–¼, 
					’P‰¿, 
					”—Ê, 
					d“ü‹àŠz, 
					Á”ïÅŠz, 
					‡Œvd“ü‹àŠz )
			SELECT 
					S_d“ü“`•[HF.Šé‹ÆCD, 
					@varSessionID, 
					@varSysDate,
					S_d“ü“`•[HF.d“üæCD, 
					S_d“ü“`•[HF.‰È–ÚCD, 
					S_d“ü“`•[HF.“X•ÜCD, 
					S_d“ü“`•[HF.¸Zd“ü“ú, 
					0, 
					S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†, 
					CASE S_d“ü“`•[HF.“`•[‹æ•ª 
						WHEN 1 THEN '•Ô•i'
						WHEN 2 THEN '’[”'
					END,
					S_d“ü“`•[MF.s”Ô†, 
					S_d“ü“`•[MF.Šé‹ÆHŞCD, 
					M_Šé‹ÆHŞ.Šé‹ÆHŞ–¼Ì,
					S_d“ü“`•[MF.d“ü’P‰¿, 
					S_d“ü“`•[MF.d“ü”—Ê, 
					CASE S_d“ü“`•[HF.“`•[‹æ•ª 
						WHEN 1 THEN -(S_d“ü“`•[MF.d“ü‹àŠz)
						ELSE S_d“ü“`•[MF.d“ü‹àŠz
					END,
					CASE S_d“ü“`•[MF.s”Ô† WHEN 1 THEN
						CASE S_d“ü“`•[HF.“`•[‹æ•ª 
							WHEN 1 THEN -(S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz)
							ELSE S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz
						END
					ELSE 0
					END,
					CASE S_d“ü“`•[MF.s”Ô† WHEN 1 THEN
						CASE S_d“ü“`•[HF.“`•[‹æ•ª 
							WHEN 1 THEN -[“`•[‡Œv‹àŠz]-[“`•[ŠOÅÁ”ïÅ‹àŠz]
							ELSE [“`•[‡Œv‹àŠz]+[“`•[ŠOÅÁ”ïÅ‹àŠz]
						END
					ELSE 0
					END
			FROM 
					S_d“ü“`•[HF INNER JOIN S_d“ü“`•[MF 
				    ON (S_d“ü“`•[HF.Šé‹ÆCD = S_d“ü“`•[MF.Šé‹ÆCD) 
				  AND (S_d“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_d“ü“`•[MF.Šé‹Æ“`•[”Ô†)
				 LEFT JOIN M_Šé‹ÆHŞ 
				    ON (S_d“ü“`•[MF.Šé‹ÆCD = M_Šé‹ÆHŞ.Šé‹ÆCD) 
				  AND (S_d“ü“`•[MF.Šé‹ÆHŞCD = M_Šé‹ÆHŞ.Šé‹ÆHŞCD)
			WHERE 
					S_d“ü“`•[HF.Šé‹ÆCD=@intKigyouCd 
				   AND S_d“ü“`•[HF.d“üæCD=@intShiiresakiCd
				   AND S_d“ü“`•[HF.¸Zd“ü“ú>=@varDateF
				   AND S_d“ü“`•[HF.¸Zd“ü“ú<=@varDateT		
				   AND S_d“ü“`•[HF.x•¥‹æ•ª=0
				   AND ((S_d“ü“`•[HF.“`•[‹æ•ª=2)  /* and S_d“ü“`•[HF.“`•[‡Œv‹àŠz<>0)*/
				   OR    (S_d“ü“`•[HF.“`•[‹æ•ª<>2))

			/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Áix•¥“`•[j */
			INSERT INTO WK_d“üæŒ³’  ( 
					Šé‹ÆCD, 
					SESSIONID, 
					ì¬“ú,
					d“üæCD, 
					d“ü”NŒ“ú, 
					d“ü‹æ•ª, 
					“`•[”Ô†, 
					s”Ô†, 
					¤•i”Ô†, 
					¤•i–¼, 
					x•¥‹àŠz )
			SELECT 
					K_x•¥“`•[HF.Šé‹ÆCD, 
					@varSessionID, 
					@varSysDate,
					K_x•¥“`•[HF.d“üæCD, 
					K_x•¥“`•[HF.x•¥“ú, 
					1, 
					K_x•¥“`•[HF.“`•[”Ô†, 
					K_x•¥“`•[MF.s”Ô†, 
					K_x•¥“`•[MF.x•¥•û–@, 
					CASE K_x•¥“`•[MF.x•¥•û–@ 
						WHEN 0 THEN 'U'
						WHEN 1 THEN 'Œ»‹à'
						WHEN 2 THEN '¬Øè'
						WHEN 3 THEN 'èŒ`'
						WHEN 4 THEN '‘ŠE'
						WHEN 5 THEN '’lˆø'
						WHEN 6 THEN 'è”—¿' 					
					END,
					K_x•¥“`•[MF.x•¥‹àŠz
			FROM
					K_x•¥“`•[HF INNER JOIN K_x•¥“`•[MF 
				    ON (K_x•¥“`•[HF.Šé‹ÆCD = K_x•¥“`•[MF.Šé‹ÆCD) 
				  AND (K_x•¥“`•[HF.“`•[”Ô† = K_x•¥“`•[MF.“`•[”Ô†)
		
			WHERE 
					K_x•¥“`•[HF.Šé‹ÆCD=@intKigyouCd 
				   AND K_x•¥“`•[HF.d“üæCD=@intShiiresakiCd
				   AND K_x•¥“`•[HF.x•¥“ú>=@varDateF
				   AND K_x•¥“`•[HF.x•¥“ú<=@varDateT


		END

	END



	SET @numIdx = @numIdx + 1
	SET @numStart =  @numStart + 10

END

	/* d“üæ–¼XV */
 	UPDATE
		WK_d“üæŒ³’ 
	SET
		WK_d“üæŒ³’ .d“üæ–¼ = M_Šé‹Æd“üæ.d“üæ—ªÌ,
		WK_d“üæŒ³’ .ÅŒvZ‹æ•ª = M_Šé‹Æd“üæ.Á”ïÅŒvZ‹æ•ª
	FROM
		M_Šé‹Æd“üæ
	WHERE 		
		WK_d“üæŒ³’ .SESSIONID = @varSessionID
	and	WK_d“üæŒ³’ .ì¬“ú    = @varSysDate
	and 	M_Šé‹Æd“üæ.Šé‹ÆCD = @intKigyouCd
	and 	WK_d“üæŒ³’ .d“üæCD=M_Šé‹Æd“üæ.d“üæCD


 	/* “X•Ü–¼XV */
	UPDATE
		WK_d“üæŒ³’ 
	SET
		WK_d“üæŒ³’ .“X•Ü–¼Ì = M_“X•Ü.“X•Ü–¼Ì
	FROM
		M_“X•Ü
	WHERE 		
		WK_d“üæŒ³’ .SESSIONID = @varSessionID
	and	WK_d“üæŒ³’ .ì¬“ú    = @varSysDate
	and 	M_“X•Ü.Šé‹ÆCD = @intKigyouCd
	and 	WK_d“üæŒ³’ .“X•ÜCD=M_“X•Ü.“X•ÜCD


	/* Šé‹Æ–¼XV */
 	UPDATE
		WK_d“üæŒ³’ 
	SET
		WK_d“üæŒ³’ .Šé‹Æ–¼Ì = M_Šé‹Æ.Šé‹Æ—ªÌ
	FROM
		M_Šé‹Æ
	WHERE 		
		WK_d“üæŒ³’ .SESSIONID = @varSessionID
	and	WK_d“üæŒ³’ .ì¬“ú    = @varSysDate
	and 	M_Šé‹Æ.Šé‹ÆCD = @intKigyouCd



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

