if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_”„ã“`•[_”­s]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_”„ã“`•[_”­s]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO




CREATE                      PROCEDURE PJ_”„ã“`•[_”­s
	 @varSessionID varchar(20)		/* ¾¯¼®ÝID */
	,@varSysDate varchar(19)		/* ì¬“úŽž */
	,@intGyoshaCd int			/* ‹ÆŽÒCD */
	,@intGyoshaEigyoCd int		/* ‰c‹ÆŠCD */
	,@intKigyouCdF int			/* Šé‹ÆCDiFROMj */
	,@intKigyouCdT int			/* Šé‹ÆCDiTOj */
	,@varDateF varchar(10)		/* o‰×“úFROM */
	,@varDateT varchar(10)		/* o‰×“úTO */
	,@intShutsuryokuKbn int		/* o—Í‹æ•ªy0FŠm’è•ª‚Ì‚Ý  1F‘S‚Äz */
	,@intHakkoKbn int			/* ”­s‹æ•ªy0F”­s  1FÄ”­sz */
	,@varMeisaiData varchar(5000)	/* –¾×ƒf[ƒ^iŠé‹ÆCDE“`•[”Ô†j */
	,@intMeisaiCnt int			/* –¾×ƒJƒEƒ“ƒg */
	,@varUserID varchar(8)		/* Õ°»Þ°ID */
	,@intTenpoCdF int			/* “X•ÜCDiFROMj */
	,@intTenpoCdT int			/* “X•ÜCDiTOj */

AS

/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼	: PJ_”„ã“`•[_”­s
//  ”Å”	: 001
//  ‹@”\ŠT—v	: ”„ã“`•[HFE“üo‰×—\’è“`•[HF‚©‚çÃÞ°À‚ð’ŠoiƒŒƒ|[ƒg—pj
//  ˆø”	: 	@varSessionID	¾¯¼®ÝID
			@varSysDate		ì¬“úŽž
			@intGyoshaCd 	‹ÆŽÒCD
			@intGyoshaEigyoCd@‰c‹ÆŠCD
			@intKigyouCdF 	Šé‹ÆCDiFROMj
			@intKigyouCdT 	Šé‹ÆCDiTOj
			@varDateF 		o‰×“úiFROMj
			@varDateT 		o‰×“úiTOj
			@intShutsuryokuKbn o—Í‹æ•ªy0FŠm’è•ª‚Ì‚Ý 1F‘S‚Äz
			@intHakkoKbn		”­s‹æ•ªy0F”­s   1FÄ”­sz
			@varMeisaiData	–¾×ƒf[ƒ^iŠé‹ÆCDE“`•[”Ô†j			
			@intMeisaiCnt 	–¾×ƒJƒEƒ“ƒg
			@varUserID 		Õ°»Þ°ID
			@intTenpoCdF 	“X•ÜCDiFROMj
			@intTenpoCdT 	“X•ÜCDiTOj
//  –ß‚è’l	:
//  ”õl	:
//  XV—š—ð@: 2001/02/20 	Ver 001 	by ‘å’J
//  XV—š—ð@: 2001/03/26 	Ver 002 	by ‘å’J
//  XV—š—ð@: 2001/03/30 	Ver 003 	by ŽR‘º
//  XV—š—ð@: 2001/04/12 	Ver 004 	by ŽR‘º	‰c‹ÆŠ‚ððŒ‚É’Ç‰Á
//  XV—š—ð@: 2001/04/26 	Ver 005 	by ‘å’J	“X•ÜCD‚ððŒ‚É’Ç‰Á
//  XV—š—ð@: 2002/09/02	Ver 006 	by ŽÄ“c	WJ_”„ã“`•[‚É“`•[‹æ•ª‚Æ”„ã“ú‚ð’Ç‰Á
//  XV—š—ð@: 2002/09/11  rev 1.2.0 	•Ô•i‚Í‹àŠzƒ}ƒCƒiƒX•\Ž¦ 		by ŽR‘º
//			  : 2003/11/10  rev 3.11.10 	ƒŒƒXƒ|ƒ“ƒX‰ü‘P 		by ŽR‘º
//			  : 2003/11/13  rev 3.11.13 	“`•[”­sŽž‚ÍXV“ú•t‚ÍXV‚µ‚È‚¢‚æ‚¤‚É•ÏX 		by ŽR‘º
//			  : 2004/03/08  rev 4.3.8 	“`•[‹àŠz‚ª“üo‰×‚Æ”„ã“`•[‚ÅˆÙ‚È‚éê‡‚ÉƒGƒ‰[‚É‚È‚éƒoƒOC³	by ŽR‘º
//			  : 2004/06/22  rev 4.6.22 	XV‡˜‚Ì•ÏX(ƒfƒbƒhƒƒbƒN‘Îô) “üoHFË”„“`HF@‚ð@”„“`HFË“üoHF‚É	by ŽR‘º
//ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ*/

SET NoCount ON




/*------------------*/
/*       ’è‹`       	     */
/*------------------*/

DECLARE @intKigyoCd int				/* Šé‹ÆCD */
DECLARE @intDenpyo int				/* “`•[”Ô† */
DECLARE @numIdx int				/* ƒ‹[ƒvƒJƒEƒ“ƒ^ */
DECLARE @numStart int				/* ŠJŽn•¶ŽšˆÊ’u */
DECLARE @varSystemDate varchar(19)		/* ¼½ÃÑ“ú•t */

/*------------------*/
/*       ˆ—      	     */
/*------------------*/



BEGIN TRANSACTION	/* ƒgƒ‰ƒ“ƒUƒNƒVƒ‡ƒ“ */

/* ”­s‹æ•ª */
IF (@intHakkoKbn=0)
/* ”­s */
	BEGIN
	SET @varSystemDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

	/* o—Í‹æ•ª */
		IF (@intShutsuryokuKbn=0)
		/* Šm’è•ª‚Ì‚Ý */
			BEGIN
		
			/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Ái”„ã“`•[j */
				INSERT INTO WJ_”„ã“`•[ ( 
						Šé‹ÆCD, 
						SESSIONID,
						ì¬“úŽž,
						“X•ÜCD,
						•ª—ÞCD,
						“`•[”Ô†,
						“`•[‹æ•ª,
						Žd“üæCD,
						”„ã“ú,
						”­’“ú,
						”[•i“ú,
						s”Ô†,
						Šé‹ÆHÞCD,
						‹ÆŽÒHÞCD,
						”­’”—Ê,
						o‰×”,
						“X•Ü’P‰¿,
						“X•Ü‹àŠz )		
				SELECT
					S_”„ã“`•[HF.Šé‹ÆCD,
					@varSessionID,
					@varSysDate,
					S_”„ã“`•[HF.“X•ÜCD,
					S_”„ã“`•[HF.•”–åCD,
					S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†,
					S_”„ã“`•[HF.“`•[‹æ•ª,
					S_”„ã“`•[HF.Žd“üæCD,
					S_”„ã“`•[HF.”„ã“ú,
					S_”„ã“`•[HF.”­’“ú,
					S_”„ã“`•[HF.o‰×“ú,
					S_”„ã“`•[MF.s”Ô†,
					S_”„ã“`•[MF.Šé‹ÆHÞCD,
					S_”„ã“`•[MF.‹ÆŽÒHÞCD,
					S_”„ã“`•[MF.”­’”—Ê,
					S_”„ã“`•[MF.o‰×”—Ê * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
					S_”„ã“`•[MF.“X•Ü”„ã’P‰¿,
					S_”„ã“`•[MF.“X•Ü”„ã‹àŠz * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END
				FROM 
						(SELECT * FROM S_”„ã“`•[HF 
						WHERE
							S_”„ã“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
						AND	S_”„ã“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
						AND	S_”„ã“`•[HF.Žd“üæCD=@intGyoshaCd
						AND	S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
						AND	S_”„ã“`•[HF.”„ã“ú  BETWEEN @varDateF AND @varDateT
						AND	S_”„ã“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn) AS S_”„ã“`•[HF
					LEFT JOIN S_”„ã“`•[MF 
				    ON (S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD) 
				  AND (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô†)

				IF @@error <> 0 GOTO Error_RollBack


			END
		ELSE
		/* ‘S‚Ä */
			BEGIN

			/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Ái”„ã“`•[j */
				INSERT INTO WJ_”„ã“`•[ ( 
						Šé‹ÆCD, 
 						SESSIONID,
						ì¬“úŽž,
						“X•ÜCD,
						•ª—ÞCD,
						“`•[”Ô†,
						“`•[‹æ•ª,
						Žd“üæCD,
						”„ã“ú,
						”­’“ú,
						”[•i“ú,
						s”Ô†,
						Šé‹ÆHÞCD,
						‹ÆŽÒHÞCD,
						”­’”—Ê,
						o‰×”,
						“X•Ü’P‰¿,
						“X•Ü‹àŠz )		
				SELECT
					S_”„ã“`•[HF.Šé‹ÆCD,
					@varSessionID,
					@varSysDate,
					S_”„ã“`•[HF.“X•ÜCD,
					S_”„ã“`•[HF.•”–åCD,
					S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†,
					S_”„ã“`•[HF.“`•[‹æ•ª,
					S_”„ã“`•[HF.Žd“üæCD,
					S_”„ã“`•[HF.”„ã“ú,
					S_”„ã“`•[HF.”­’“ú,
					S_”„ã“`•[HF.o‰×“ú,
					S_”„ã“`•[MF.s”Ô†,
					S_”„ã“`•[MF.Šé‹ÆHÞCD,
					S_”„ã“`•[MF.‹ÆŽÒHÞCD,
					S_”„ã“`•[MF.”­’”—Ê,
					S_”„ã“`•[MF.o‰×”—Ê * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
					S_”„ã“`•[MF.“X•Ü”„ã’P‰¿,
					S_”„ã“`•[MF.“X•Ü”„ã‹àŠz * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END
				FROM 
						(SELECT * FROM S_”„ã“`•[HF 
						WHERE
							S_”„ã“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
						AND	S_”„ã“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
						AND	S_”„ã“`•[HF.Žd“üæCD=@intGyoshaCd
						AND	S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
						AND	S_”„ã“`•[HF.”„ã“ú  BETWEEN @varDateF AND @varDateT
						AND	S_”„ã“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn) AS S_”„ã“`•[HF
				LEFT JOIN S_”„ã“`•[MF 
				    ON (S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD) 
				  AND (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô†)
		
				UNION 
				SELECT
					S_“üo‰×—\’è“`•[HF.Šé‹ÆCD,
					@varSessionID,
					@varSysDate,
					S_“üo‰×—\’è“`•[HF.“X•ÜCD,
					S_“üo‰×—\’è“`•[HF.•”–åCD,
					S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô†,
					S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª,
					S_“üo‰×—\’è“`•[HF.Žd“üæCD,
					S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú,
					S_“üo‰×—\’è“`•[HF.”­’“ú,
					S_“üo‰×—\’è“`•[HF.Žd“ü“ú,
					S_“üo‰×—\’è“`•[MF.s”Ô†,
					S_“üo‰×—\’è“`•[MF.Šé‹ÆHÞCD,
					S_“üo‰×—\’è“`•[MF.‹ÆŽÒHÞCD,
					S_“üo‰×—\’è“`•[MF.”­’”—Ê,
					S_“üo‰×—\’è“`•[MF.o‰×”—Ê * CASE WHEN S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
					S_“üo‰×—\’è“`•[MF.“X•ÜŽd“ü’P‰¿,
					S_“üo‰×—\’è“`•[MF.“X•ÜŽd“ü‹àŠz * CASE WHEN S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END
				FROM 
						(SELECT * FROM S_“üo‰×—\’è“`•[HF 
						WHERE
							S_“üo‰×—\’è“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
						AND	S_“üo‰×—\’è“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
						AND	S_“üo‰×—\’è“`•[HF.Žd“üæCD=@intGyoshaCd
						AND	S_“üo‰×—\’è“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
						AND	S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú  BETWEEN @varDateF AND @varDateT
						AND	S_“üo‰×—\’è“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn
						AND S_“üo‰×—\’è“`•[HF.o‰×Šm’èÌ×¸Þ=0) AS S_“üo‰×—\’è“`•[HF
				LEFT JOIN S_“üo‰×—\’è“`•[MF 
				   ON (S_“üo‰×—\’è“`•[HF.Šé‹ÆCD = S_“üo‰×—\’è“`•[MF.Šé‹ÆCD) 
				  AND (S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô† = S_“üo‰×—\’è“`•[MF.Šé‹Æ“`•[”Ô†)
		
--				AND	right('00000000' + CONVERT(varchar,S_“üo‰×—\’è“`•[HF.Šé‹ÆCD),8) 
--				       + right('00000000' + CONVERT(varchar,S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô†),8) 
--				NOT IN  (SELECT right('00000000' + CONVERT(varchar,S_”„ã“`•[HF.Šé‹ÆCD),8) 
--					             + right('00000000' + CONVERT(varchar,S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†),8) 
--					   FROM S_”„ã“`•[HF)

				IF @@error <> 0 GOTO Error_RollBack

		END


		/* ”„ã“`•[i“`•[”­s‹æ•ªjXV */
		UPDATE
			S_”„ã“`•[HF
		SET
			S_”„ã“`•[HF.“`•[”­s‹æ•ª = 1
--			S_”„ã“`•[HF.Õ°»ÞID = @varUserID,
--			S_”„ã“`•[HF.XV“ú•t = @varSystemDate
		WHERE
			S_”„ã“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
		AND	S_”„ã“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
		AND	S_”„ã“`•[HF.Žd“üæCD=@intGyoshaCd
		AND	S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
		AND	S_”„ã“`•[HF.”„ã“ú  BETWEEN @varDateF AND @varDateT
		AND	S_”„ã“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn	

	IF @@error <> 0 GOTO Error_RollBack

		IF (@intShutsuryokuKbn=0)
		/* Šm’è•ª‚Ì‚Ý */
			BEGIN
				/* “üo‰×—\’è“`•[i“`•[”­s‹æ•ªjXV */
				UPDATE
					S_“üo‰×—\’è“`•[HF
				SET
					S_“üo‰×—\’è“`•[HF.“`•[”­s‹æ•ª = 1
--					S_“üo‰×—\’è“`•[HF.Õ°»ÞID = @varUserID,
--					S_“üo‰×—\’è“`•[HF.XV“ú•t = @varSystemDate
				WHERE

					S_“üo‰×—\’è“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
				AND	S_“üo‰×—\’è“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
				AND	S_“üo‰×—\’è“`•[HF.Žd“üæCD=@intGyoshaCd
				AND	S_“üo‰×—\’è“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
				AND	S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú BETWEEN @varDateF AND @varDateT
				AND	S_“üo‰×—\’è“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn
				AND	S_“üo‰×—\’è“`•[HF.o‰×Šm’èÌ×¸Þ=1
	
				IF @@error <> 0 GOTO Error_RollBack
			END
		ELSE
			BEGIN
				/* “üo‰×—\’è“`•[i“`•[”­s‹æ•ªjXV */
				UPDATE
					S_“üo‰×—\’è“`•[HF
				SET
					S_“üo‰×—\’è“`•[HF.“`•[”­s‹æ•ª = 1
--					S_“üo‰×—\’è“`•[HF.Õ°»ÞID = @varUserID,
--					S_“üo‰×—\’è“`•[HF.XV“ú•t = @varSystemDate
				WHERE

					S_“üo‰×—\’è“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
				AND	S_“üo‰×—\’è“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
				AND	S_“üo‰×—\’è“`•[HF.Žd“üæCD=@intGyoshaCd
				AND	S_“üo‰×—\’è“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
				AND	S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú BETWEEN @varDateF AND @varDateT
				AND	S_“üo‰×—\’è“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn
	
				IF @@error <> 0 GOTO Error_RollBack
			END
	END


ELSE
/* Ä”­s */
	BEGIN

		/* Šé‹ÆCDE“`•[”Ô†‚ðŽæ“¾ */
		SET @numIdx = 1
		SET @numStart = 1
		WHILE @numIdx <= @intMeisaiCnt
		BEGIN
			SET @intKigyoCd=CONVERT(numeric,SUBSTRING(@varMeisaiData,@numStart,8))	/* Šé‹ÆCD */
			SET @intDenpyo=CONVERT(numeric,SUBSTRING(@varMeisaiData,@numStart+8,8))	/* “`•[”Ô† */

		/* o—Í‹æ•ª */
			IF (@intShutsuryokuKbn=0)
			/* Šm’è•ª‚Ì‚Ý */
				BEGIN
	
				/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Ái”„ã“`•[j */
					INSERT INTO WJ_”„ã“`•[ ( 
							Šé‹ÆCD, 
	 						SESSIONID,
							ì¬“úŽž,
							“X•ÜCD,
							•ª—ÞCD,
							“`•[”Ô†,
							“`•[‹æ•ª,
							Žd“üæCD,
							”„ã“ú,
							”­’“ú,
							”[•i“ú,
							s”Ô†,
							Šé‹ÆHÞCD,
							‹ÆŽÒHÞCD,
							”­’”—Ê,
							o‰×”,
							“X•Ü’P‰¿,
							“X•Ü‹àŠz )		
					SELECT
						S_”„ã“`•[HF.Šé‹ÆCD,
						@varSessionID,
						@varSysDate,
						S_”„ã“`•[HF.“X•ÜCD,
						S_”„ã“`•[HF.•”–åCD,
						S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†,
						S_”„ã“`•[HF.“`•[‹æ•ª,
						S_”„ã“`•[HF.Žd“üæCD,
						S_”„ã“`•[HF.”„ã“ú,
						S_”„ã“`•[HF.”­’“ú,
						S_”„ã“`•[HF.o‰×“ú,
						S_”„ã“`•[MF.s”Ô†,
						S_”„ã“`•[MF.Šé‹ÆHÞCD,
						S_”„ã“`•[MF.‹ÆŽÒHÞCD,
						S_”„ã“`•[MF.”­’”—Ê,
						S_”„ã“`•[MF.o‰×”—Ê * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
						S_”„ã“`•[MF.“X•Ü”„ã’P‰¿,
						S_”„ã“`•[MF.“X•Ü”„ã‹àŠz * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END
					FROM 
						(SELECT * FROM S_”„ã“`•[HF 
						WHERE
							S_”„ã“`•[HF.Šé‹ÆCD = @intKigyoCd
						AND	S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = @intDenpyo) AS S_”„ã“`•[HF
					LEFT JOIN S_”„ã“`•[MF 
					   ON (S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD) 
					  AND (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô†)
--					AND	S_”„ã“`•[HF.Žd“üæCD=@intGyoshaCd
--					AND	S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
--					AND	S_”„ã“`•[HF.”„ã“ú  BETWEEN @varDateF AND @varDateT
--					AND	S_”„ã“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn
	
				END
			ELSE
			/* ‘S‚Ä */
				BEGIN
	
				/* ƒ[ƒNƒe[ƒuƒ‹‚Éƒf[ƒ^’Ç‰Ái”„ã“`•[j */
					INSERT INTO WJ_”„ã“`•[ ( 
							Šé‹ÆCD, 
 							SESSIONID,
							ì¬“úŽž,
							“X•ÜCD,
							•ª—ÞCD,
							“`•[”Ô†,
							“`•[‹æ•ª,
							Žd“üæCD,
							”„ã“ú,
							”­’“ú,
							”[•i“ú,
							s”Ô†,
							Šé‹ÆHÞCD,
							‹ÆŽÒHÞCD,
							”­’”—Ê,
							o‰×”,
							“X•Ü’P‰¿,
							“X•Ü‹àŠz )		
					SELECT
						S_”„ã“`•[HF.Šé‹ÆCD,
						@varSessionID,
						@varSysDate,	
						S_”„ã“`•[HF.“X•ÜCD,
						S_”„ã“`•[HF.•”–åCD,
						S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†,
						S_”„ã“`•[HF.“`•[‹æ•ª,
						S_”„ã“`•[HF.Žd“üæCD,
						S_”„ã“`•[HF.”„ã“ú,
						S_”„ã“`•[HF.”­’“ú,
						S_”„ã“`•[HF.o‰×“ú,
						S_”„ã“`•[MF.s”Ô†,
						S_”„ã“`•[MF.Šé‹ÆHÞCD,
						S_”„ã“`•[MF.‹ÆŽÒHÞCD,
						S_”„ã“`•[MF.”­’”—Ê,
						S_”„ã“`•[MF.o‰×”—Ê * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
						S_”„ã“`•[MF.“X•Ü”„ã’P‰¿,
						S_”„ã“`•[MF.“X•Ü”„ã‹àŠz * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END
					FROM 
						(SELECT * FROM S_”„ã“`•[HF 
						WHERE
							S_”„ã“`•[HF.Šé‹ÆCD = @intKigyoCd
						AND	S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = @intDenpyo) AS S_”„ã“`•[HF
					LEFT JOIN S_”„ã“`•[MF 
				     ON (S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD) 
				    AND (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô†)
--					AND	S_”„ã“`•[HF.Žd“üæCD=@intGyoshaCd
--					AND	S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
--					AND	S_”„ã“`•[HF.”„ã“ú  BETWEEN @varDateF AND @varDateT
--					AND	S_”„ã“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn
			
					UNION 
	
					SELECT
						S_“üo‰×—\’è“`•[HF.Šé‹ÆCD,
						@varSessionID,
						@varSysDate,
						S_“üo‰×—\’è“`•[HF.“X•ÜCD,
						S_“üo‰×—\’è“`•[HF.•”–åCD,
						S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô†,
						S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª,
						S_“üo‰×—\’è“`•[HF.Žd“üæCD,
						S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú,
						S_“üo‰×—\’è“`•[HF.”­’“ú,
						S_“üo‰×—\’è“`•[HF.Žd“ü“ú,
						S_“üo‰×—\’è“`•[MF.s”Ô†,
						S_“üo‰×—\’è“`•[MF.Šé‹ÆHÞCD,
						S_“üo‰×—\’è“`•[MF.‹ÆŽÒHÞCD,
						S_“üo‰×—\’è“`•[MF.”­’”—Ê,
						S_“üo‰×—\’è“`•[MF.o‰×”—Ê * CASE WHEN S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
						S_“üo‰×—\’è“`•[MF.“X•ÜŽd“ü’P‰¿,
						S_“üo‰×—\’è“`•[MF.“X•ÜŽd“ü‹àŠz * CASE WHEN S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END
					FROM 
						(SELECT * FROM S_“üo‰×—\’è“`•[HF 
						WHERE
							S_“üo‰×—\’è“`•[HF.Šé‹ÆCD = @intKigyoCd
						AND	S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô† = @intDenpyo
						AND S_“üo‰×—\’è“`•[HF.o‰×Šm’èÌ×¸Þ=0) AS S_“üo‰×—\’è“`•[HF
					LEFT JOIN S_“üo‰×—\’è“`•[MF 
					   ON (S_“üo‰×—\’è“`•[HF.Šé‹ÆCD = S_“üo‰×—\’è“`•[MF.Šé‹ÆCD) 
					  AND (S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô† = S_“üo‰×—\’è“`•[MF.Šé‹Æ“`•[”Ô†)
			
--					AND	S_“üo‰×—\’è“`•[HF.Žd“üæCD=@intGyoshaCd
--					AND	S_“üo‰×—\’è“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
--					AND	S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú BETWEEN @varDateF AND @varDateT
--					AND	S_“üo‰×—\’è“`•[HF.“`•[”­s‹æ•ª=@intHakkoKbn
--					AND	right('00000000' + CONVERT(varchar,S_“üo‰×—\’è“`•[HF.Šé‹ÆCD),8) 
--					       + right('00000000' + CONVERT(varchar,S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô†),8) 
--					NOT IN  (SELECT right('00000000' + CONVERT(varchar,S_”„ã“`•[HF.Šé‹ÆCD),8) 
--						             + right('00000000' + CONVERT(varchar,S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†),8) 
--						   FROM S_”„ã“`•[HF)
	
		
			END

			SET @numIdx = @numIdx + 1
			SET @numStart =  @numStart + 16
		
		END


	END


	/* Šé‹Æ–¼ */
	UPDATE
		WJ_”„ã“`•[
	SET
		WJ_”„ã“`•[.Šé‹Æ–¼ = M_Šé‹Æ.Šé‹Æ–¼Ì
	FROM
		M_Šé‹Æ
	WHERE
		WJ_”„ã“`•[.SESSIONID = @varSessionID
	and	WJ_”„ã“`•[.ì¬“úŽž   = @varSysDate
	and 	WJ_”„ã“`•[.Šé‹ÆCD=M_Šé‹Æ.Šé‹ÆCD

	IF @@error <> 0 GOTO Error_RollBack


	/* “X•Ü–¼ */
	/* ðŒ‚ÉŠé‹ÆCD’Ç‰Á@By ŽR‘º 2001/03/30 */
	UPDATE
		WJ_”„ã“`•[
	SET
		WJ_”„ã“`•[.“X•Ü–¼ = M_“X•Ü.“X•Ü–¼Ì
	FROM
		M_“X•Ü
	WHERE
		WJ_”„ã“`•[.SESSIONID = @varSessionID
	and	WJ_”„ã“`•[.ì¬“úŽž    = @varSysDate
	and 	WJ_”„ã“`•[.Šé‹ÆCD=M_“X•Ü.Šé‹ÆCD	
	and 	WJ_”„ã“`•[.“X•ÜCD=M_“X•Ü.“X•ÜCD

	IF @@error <> 0 GOTO Error_RollBack


	/* Žd“üæ–¼ */
	UPDATE
		WJ_”„ã“`•[
	SET
		WJ_”„ã“`•[.Žd“üæ–¼ = M_Žd“üæ.Žd“üæ–¼Ì
	FROM
		M_Žd“üæ
	WHERE
		WJ_”„ã“`•[.SESSIONID = @varSessionID
	and	WJ_”„ã“`•[.ì¬“úŽž    = @varSysDate
	and 	WJ_”„ã“`•[.Žd“üæCD=M_Žd“üæ.Žd“üæCD

	IF @@error <> 0 GOTO Error_RollBack


	/* Šé‹ÆHÞ–¼E‹ÆŽÒHÞ–¼E‹KŠiE”­’“ü”E”­’’PˆÊ */
	UPDATE
		WJ_”„ã“`•[
	SET
		WJ_”„ã“`•[.Šé‹ÆHÞ–¼ = VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞ–¼Ì,
		WJ_”„ã“`•[.‹ÆŽÒHÞ–¼ = 	(CASE WHEN WJ_”„ã“`•[.”[•i“ú >= VM_Šé‹Æ“X•ÜHÞ.VŽd“üæŠJŽn“ú 
						THEN VM_Šé‹Æ“X•ÜHÞ.V‹ÆŽÒHÞ–¼Ì 
						ELSE VM_Šé‹Æ“X•ÜHÞ.‹ÆŽÒHÞ–¼Ì END),
		WJ_”„ã“`•[.‹KŠi = (CASE WHEN WJ_”„ã“`•[.”[•i“ú >= VM_Šé‹Æ“X•ÜHÞ.VŽd“üæŠJŽn“ú 
						THEN VM_Šé‹Æ“X•ÜHÞ.V‹KŠi 
						ELSE VM_Šé‹Æ“X•ÜHÞ.‹KŠi END),
		WJ_”„ã“`•[.“ü” = (CASE WHEN WJ_”„ã“`•[.”[•i“ú >= VM_Šé‹Æ“X•ÜHÞ.VŽd“üæŠJŽn“ú 
						THEN VM_Šé‹Æ“X•ÜHÞ.V”­’“ü” 
						ELSE VM_Šé‹Æ“X•ÜHÞ.”­’“ü” END),
		WJ_”„ã“`•[.”­’’PˆÊ = (CASE WHEN WJ_”„ã“`•[.”[•i“ú >= VM_Šé‹Æ“X•ÜHÞ.VŽd“üæŠJŽn“ú 
						THEN VM_Šé‹Æ“X•ÜHÞ.V”­’’PˆÊ 
						ELSE VM_Šé‹Æ“X•ÜHÞ.”­’’PˆÊ END)
	FROM
		VM_Šé‹Æ“X•ÜHÞ
	WHERE
		WJ_”„ã“`•[.SESSIONID = @varSessionID
	and	WJ_”„ã“`•[.ì¬“úŽž    = @varSysDate
	and 	WJ_”„ã“`•[.Šé‹ÆCD=VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD
	and 	WJ_”„ã“`•[.Šé‹ÆHÞCD=VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞCD
	and 	WJ_”„ã“`•[.“X•ÜCD=VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD

	IF @@error <> 0 GOTO Error_RollBack

	
	/* ’PˆÊ–¼ */
	UPDATE
		WJ_”„ã“`•[
	SET
		WJ_”„ã“`•[.”­’’PˆÊ = M_’PˆÊ.’PˆÊ–¼Ì
	FROM
		M_’PˆÊ
	WHERE
		WJ_”„ã“`•[.SESSIONID = @varSessionID
	and	WJ_”„ã“`•[.ì¬“úŽž   = @varSysDate
	and 	WJ_”„ã“`•[.”­’’PˆÊ   = M_’PˆÊ.’PˆÊCD

	IF @@error <> 0 GOTO Error_RollBack


	/* ”­’“úE”[•i“ú */
	UPDATE
		WJ_”„ã“`•[
	SET
		WJ_”„ã“`•[.”„ã“ú = REPLACE(WJ_”„ã“`•[.”„ã“ú,'/','') + left(datename(weekday,WJ_”„ã“`•[.”„ã“ú),1),
		WJ_”„ã“`•[.”­’“ú = REPLACE(WJ_”„ã“`•[.”­’“ú,'/','') + left(datename(weekday,WJ_”„ã“`•[.”­’“ú),1),
		WJ_”„ã“`•[.”[•i“ú = REPLACE(WJ_”„ã“`•[.”[•i“ú,'/','') + left(datename(weekday,WJ_”„ã“`•[.”[•i“ú),1)
	WHERE
		WJ_”„ã“`•[.SESSIONID = @varSessionID
	and	WJ_”„ã“`•[.ì¬“úŽž   = @varSysDate

	IF @@error <> 0 GOTO Error_RollBack





	COMMIT TRANSACTION		/* ƒRƒ~ƒbƒg */
	RETURN 0

/* ƒGƒ‰[Žžˆ— */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ƒ[ƒ‹ƒoƒbƒN */





GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

