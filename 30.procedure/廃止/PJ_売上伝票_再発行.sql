SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



DROP  PROCEDURE PJ_”„ã“`•[_Ä”­s
GO

--CREATE              PROCEDURE PJ_”„ã“`•[_Ä”­s
--	 @intGyoshaCd int			/* ‹ÆŽÒCD */
--	,@intGyoshaEigyoCd int		/* ‰c‹ÆŠCD */
--	,@intKigyouCdF int			/* Šé‹ÆCDiFROMj */
--	,@intKigyouCdT int			/* Šé‹ÆCDiTOj */
--	,@varDateF varchar(10)		/* o‰×“úFROM */
--	,@varDateT varchar(10)		/* o‰×“úTO */
--	,@intShutsuryokuKbn int		/* o—Í‹æ•ªy0FŠm’è•ª‚Ì‚Ý  1F‘S‚Äz */
--	,@intTenpoCdF int			/* “X•ÜCDiFROMj */
--	,@intTenpoCdT int			/* “X•ÜCDiTOj */

--AS

/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼	: PJ_”„ã“`•[_Ä”­s
//  ”Å”	: 001
//  ‹@”\ŠT—v	: ”„ã“`•[HFE“üo‰×—\’è“`•[HF‚©‚çÃÞ°À‚ð’Šoi–¾×—pj
//  ˆø”	: 	@intGyoshaCd 	‹ÆŽÒCD
			@intKigyouCdF 	Šé‹ÆCDiFROMj
			@intKigyouCdT 	Šé‹ÆCDiTOj
			@varDateF 		o‰×“úiFROMj
			@varDateT 		o‰×“úiTOj
			@intShutsuryokuKbn o—Í‹æ•ªy0FŠm’è•ª‚Ì‚Ý 1F‘S‚Äz
			@intTenpoCdF	“X•ÜCDiFROMj
			@intTenpoCdT	“X•ÜCDiTOj
//  –ß‚è’l	:
//  ”õl	:
//  XV—š—ð : 2001/02/19 	Ver 001 	by ‘å’J
//		: 2001/04/09  Ver 002 	”„ã“ú,ƒ\[ƒg‚ð’Ç‰Á 		by ŽR‘º
//		: 2001/04/12  Ver 003 	ðŒ‚ÉŽd“üæ‰c‹ÆŠ‚ð’Ç‰Á 	by ŽR‘º
//		: 2001/04/26  Ver 004 	ðŒ‚É“X•ÜCD‚ð’Ç‰Á 		by ‘å’J
//		: 2002/09/02  rev 1.1.0 	€–Ú(“`•[‹æ•ª)‚ð’Ç‰Á 		by ŽR‘º
//		: 2002/09/11  rev 1.2.0 	•Ô•i‚Í‹àŠzƒ}ƒCƒiƒX•\Ž¦ 		by ŽR‘º
//		: 2003/11/10  rev 3.11.10 	ƒŒƒXƒ|ƒ“ƒX‰ü‘P 		by ŽR‘º
//		: 2004/03/08  rev 4.3.8 	“`•[‹àŠz‚ª“üo‰×‚Æ”„ã“`•[‚ÅˆÙ‚È‚éê‡‚ÉƒGƒ‰[‚É‚È‚éƒoƒOC³	by ŽR‘º
//		: 2006/06/01  rev 6.6.1 	”pŽ~	by ŽR‘º
//ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ*/

--SET NoCount ON
--
--IF (@intShutsuryokuKbn=0)
--/* Šm’è•ª‚Ì‚Ý */
--	BEGIN
--
--	/* ”„ã“`•[ */
--		SELECT
--			S_”„ã“`•[HF.Šé‹ÆCD,
--			M_Šé‹Æ.Šé‹Æ—ªÌ,
--			S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†,
--			S_”„ã“`•[HF.“X•ÜCD,
--			M_“X•Ü.“X•Ü–¼Ì,
--			S_”„ã“`•[HF.•”–åCD,
--			M_•”–å.•”–å–¼Ì,
--			S_”„ã“`•[HF.“`•[‡Œv‹àŠz * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
--			S_”„ã“`•[HF.”„ã“ú,
--			S_”„ã“`•[HF.“`•[‹æ•ª
--		FROM 
--			((S_”„ã“`•[HF 
--		LEFT JOIN M_Šé‹Æ 
--		ON 
--			S_”„ã“`•[HF.Šé‹ÆCD = M_Šé‹Æ.Šé‹ÆCD) 
--		LEFT JOIN M_“X•Ü 
--		ON 
--			(S_”„ã“`•[HF.“X•ÜCD = M_“X•Ü.“X•ÜCD) AND (S_”„ã“`•[HF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD)) 
--		LEFT JOIN M_•”–å 
--		ON 
--			(S_”„ã“`•[HF.Šé‹ÆCD = M_•”–å.Šé‹ÆCD) AND (S_”„ã“`•[HF.“X•ÜCD = M_•”–å.“X•ÜCD) AND (S_”„ã“`•[HF.•”–åCD = M_•”–å.•”–åCD)
--		WHERE
--			S_”„ã“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
--		AND	S_”„ã“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
--		AND	S_”„ã“`•[HF.Žd“üæCD=@intGyoshaCd
--		AND 	S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
--		AND	S_”„ã“`•[HF.”„ã“ú  BETWEEN @varDateF AND @varDateT
--		AND	S_”„ã“`•[HF.“`•[”­s‹æ•ª=1	
--		ORDER BY ”„ã“ú,S_”„ã“`•[HF.Šé‹ÆCD,S_”„ã“`•[HF.“X•ÜCD,S_”„ã“`•[HF.•”–åCD,Šé‹Æ“`•[”Ô†
--	END
--
--ELSE
--/* ‘S‚Ä */
--	BEGIN
--	/* ”„ã“`•[E“üo‰×—\’è“`•[ */
--		SELECT
--			S_”„ã“`•[HF.Šé‹ÆCD as Šé‹Æ,
--			M_Šé‹Æ.Šé‹Æ—ªÌ,
--			S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† as “`•[,
--			S_”„ã“`•[HF.“X•ÜCD as “X•Ü,
--			M_“X•Ü.“X•Ü–¼Ì,
--			S_”„ã“`•[HF.•”–åCD as •”–å,
--			M_•”–å.•”–å–¼Ì,
--			S_”„ã“`•[HF.“`•[‡Œv‹àŠz * CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
--			S_”„ã“`•[HF.”„ã“ú as ”„ã“ú,
--			S_”„ã“`•[HF.“`•[‹æ•ª as “`•[‹æ•ª
--		FROM 
--			((S_”„ã“`•[HF 
--		LEFT JOIN M_Šé‹Æ 
--		ON 
--			S_”„ã“`•[HF.Šé‹ÆCD = M_Šé‹Æ.Šé‹ÆCD) 
--		LEFT JOIN M_“X•Ü 
--		ON 
--			(S_”„ã“`•[HF.“X•ÜCD = M_“X•Ü.“X•ÜCD) AND (S_”„ã“`•[HF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD)) 
--		LEFT JOIN M_•”–å 
--		ON 
--			(S_”„ã“`•[HF.Šé‹ÆCD = M_•”–å.Šé‹ÆCD) AND (S_”„ã“`•[HF.“X•ÜCD = M_•”–å.“X•ÜCD) AND (S_”„ã“`•[HF.•”–åCD = M_•”–å.•”–åCD)
--		WHERE
--			S_”„ã“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
--		AND	S_”„ã“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
--		AND	S_”„ã“`•[HF.Žd“üæCD=@intGyoshaCd
--		AND 	S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
--		AND	S_”„ã“`•[HF.”„ã“ú  BETWEEN @varDateF AND @varDateT
--		AND	S_”„ã“`•[HF.“`•[”­s‹æ•ª=1
--		
--		UNION 
--		SELECT
--			S_“üo‰×—\’è“`•[HF.Šé‹ÆCD as Šé‹Æ,
--			M_Šé‹Æ.Šé‹Æ—ªÌ,
--			S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô† as “`•[,
--			S_“üo‰×—\’è“`•[HF.“X•ÜCD as “X•Ü,
--			M_“X•Ü.“X•Ü–¼Ì,
--			S_“üo‰×—\’è“`•[HF.•”–åCD as •”–å,
--			M_•”–å.•”–å–¼Ì,
--			S_“üo‰×—\’è“`•[HF.“`•[‡Œv‹àŠz * CASE WHEN S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª = 1 THEN -1 ELSE 1 END,
--			S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú as ”„ã“ú,
--			S_“üo‰×—\’è“`•[HF.“`•[‹æ•ª as “`•[‹æ•ª
--		FROM 
--			((S_“üo‰×—\’è“`•[HF 
--		LEFT JOIN M_Šé‹Æ 
--		ON 
--			S_“üo‰×—\’è“`•[HF.Šé‹ÆCD = M_Šé‹Æ.Šé‹ÆCD) 
--		LEFT JOIN M_“X•Ü 
--		ON 
--			(S_“üo‰×—\’è“`•[HF.“X•ÜCD = M_“X•Ü.“X•ÜCD) AND (S_“üo‰×—\’è“`•[HF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD)) 
--		LEFT JOIN M_•”–å 
--		ON 
--			(S_“üo‰×—\’è“`•[HF.Šé‹ÆCD = M_•”–å.Šé‹ÆCD) AND (S_“üo‰×—\’è“`•[HF.“X•ÜCD = M_•”–å.“X•ÜCD) AND (S_“üo‰×—\’è“`•[HF.•”–åCD = M_•”–å.•”–åCD)
--		WHERE
--			S_“üo‰×—\’è“`•[HF.Šé‹ÆCD BETWEEN @intKigyouCdF AND @intKigyouCdT
--		AND	S_“üo‰×—\’è“`•[HF.“X•ÜCD  BETWEEN @intTenpoCdF AND @intTenpoCdT
--		AND	S_“üo‰×—\’è“`•[HF.Žd“üæCD=@intGyoshaCd
--		AND 	S_“üo‰×—\’è“`•[HF.Žd“üæ‰c‹ÆŠCD=@intGyoshaEigyoCd
--		AND	S_“üo‰×—\’è“`•[HF.¸ŽZŽd“ü“ú BETWEEN @varDateF AND @varDateT
--		AND	S_“üo‰×—\’è“`•[HF.“`•[”­s‹æ•ª=1
--		AND S_“üo‰×—\’è“`•[HF.o‰×Šm’èÌ×¸Þ=0
----		AND	right('00000000' + CONVERT(varchar,S_“üo‰×—\’è“`•[HF.Šé‹ÆCD),8) 
----		       + right('00000000' + CONVERT(varchar,S_“üo‰×—\’è“`•[HF.Šé‹Æ“`•[”Ô†),8) 
----		NOT IN  (SELECT right('00000000' + CONVERT(varchar,S_”„ã“`•[HF.Šé‹ÆCD),8) 
----			             + right('00000000' + CONVERT(varchar,S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†),8) 
----			   FROM S_”„ã“`•[HF)
--		ORDER BY ”„ã“ú,Šé‹Æ,“X•Ü,•”–å,“`•[
--		
--	
--	END
--
--
--
--
--
--
--
--
--
--
--
--
--
--
--GO
--SET QUOTED_IDENTIFIER OFF 
--GO
--SET ANSI_NULLS ON 
--GO

