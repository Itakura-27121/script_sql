SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO




/*™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™*/
/*   ŠÖ”–¼   : PK_”ƒŠ|Æ‡                                           */
/*   ”Å”     : 001                                                   */
/*   ‹@”\ŠT—v : ”ƒŠ|Æ‡(GKF120)‚Ì•\¦                                */
/*   ˆø”     : @agintKigyoCd int        (IN):Šé‹ÆƒR[ƒh              */
/*              @agintSiiresakiCd   varchar(8) (IN):d“üæƒR[ƒh      */
/*              @agstrNouhinbiF varchar(10) (IN):”[•i“úFROM           */
/*              @agstrNouhinbiT varchar(10) (IN):”[•i“úTO             */
/*              @agintFlg int (IN):·Šz‚ ‚è‚Ì‚İ‚©A‚·‚×‚Ä‚©H         */
/*   –ß‚è’l   : –³‚µ                                                  */
/*   ”õl     :                                                       */
/*   XV—š—ğ : 2001/04/13    Rev 1.0.0 by —Ñ“c                       */
/*   XV—š—ğ : 2001/11/05    Rev 1.0.1 by R‘º ƒoƒOC³              */
/*              ŒŸ•i‘O‚Ì“`•[‚Ì•\¦‚ª‚¨‚©‚µ‚¢ “`•[‹æ•ª‚Ìæ“¾•”•ª‚ÌC³ */
/*   XV—š—ğ : 2001/11/06    Rev 1.1.1 by R‘º d“üæ“`•[”Ô†=0‚Í•\¦*/
/*              ‚µ‚È‚¢‚æ‚¤‚É•ÏX                                      */
/*   XV—š—ğ : 2002/06/10    Rev 1.2.1 by J.Yamaguchi                */
/*              FAX‹ÆÒ‚Ío—Í‚µ‚È‚¢A‚Ü‚½Ad“üæu‘I‘ğ‚È‚µv‘Î‰     */
/*   XV—š—ğ : 2002/07/11    Rev 1.3.1 by ‚İ‚â‚¬					  */
/*	       		”­’‹æ•ª=4‚ğo—Í‚µ‚È‚¢‚æ‚¤‚É•ÏX	     			  */
/*   			2002/09/09    			by R‘º@d“ü“úo—Í‘Î‰		  */
/*   XV—š—ğ : 2002/11/21    Rev 1.4.1 by R‘º@					  */
/*	       		–¢ŒŸ•iE–¢o‰×‚ğF•ª‚¯‚·‚é‚½‚ß‚Ì€–Ú’Ç‰Á   			  */
/*   XV—š—ğ : 2003/03/20    Rev 1.5.1 by toho‘åX@				  */
/*	       		”ƒŠ|Œ“x‚Å‚ÌÆ‡‚Ö•ÏXF€–Ú’Ç‰Á‚ ‚è    			  */
/*   XV—š—ğ : 2003/04/02    Rev 1.5.2 by toho‘åX@				  */
/*	       		ƒ\[ƒg‡•s‹ï‡C³    								  */
/*   XV—š—ğ : 2003/04/07    Rev 1.5.3 by toho‘åX@				  */
/*	       		ƒ\[ƒg“úæ“¾•s‹ï‡C³    							  */
/*   XV—š—ğ : 2004/01/27    Rev 4.1.27 by R‘º@				  	  */
/*	       		V‹KŒŸõ‹@”\’Ç‰Á  	    							  */
/*	          : 2005/11/09    Rev 5.11.11 by ˆÀ”{                     */
/*	            ŒŸõğŒ‚É“X•Ü‘I‘ğ‚ğ’Ç‰Á                              */
/*	          : 2007/01/23    Rev 7.1.19 by R                      */
/*	            FCƒU[‘Î‰                                            */
/*	          : 2018/08/10    Rev18.8.10 by tamura                    */
/*	            y•Ûç‘Î‰zƒ^ƒCƒ€ƒAƒEƒgƒGƒ‰[‘Î‰(help-2973)         */
/*	          : 2019/05/08    Rev 19.5.8 by ¬ì                      */
/*	            ŒyŒ¸Å—¦‘Î‰(s-57)‚Ì‚½‚ßˆÈ‰º‚Ìˆ—‚ğ’Ç‰Á              */
/*™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™*/

ALTER           PROCEDURE [dbo].[PK_”ƒŠ|Æ‡]
	@agintKigyoCd int,				/* Šé‹ÆƒR[ƒh	*/
	@agintSiiresakiCd int,			/* d“üæƒR[ƒh */
	@agstrNouhinbiF varchar(10),	/* ”[•i“úFROM */
	@agstrNouhinbiT varchar(10),	/* ”[•i“úTO */
	@agintFlg int,					/* ·Šz‚ ‚è‚Ì‚İ‚©A‚·‚×‚Ä‚©H */
	@aglngTenpoCd int,				/* “X•ÜCD */
	@aglngTenpoKbn int,				/* “X•Ü‹æ•ª */
	@agintBaseKigyoCd int,          /* Šé‹ÆƒR[ƒh(ƒZƒbƒVƒ‡ƒ“) */
	@agintKingaku int,              /* ‹àŠz•\¦ */
	@agstrProcID varchar(10)        /* ƒvƒƒOƒ‰ƒ€ID */
AS


	SET NOCOUNT ON					/* ƒRƒƒ“ƒg‚ğ•\¦‚³‚¹‚È‚¢ */

	DECLARE @agstrQuery		nvarchar(max)	--SQL•¶š—ñ

	BEGIN
	
	/* ·Šz‚ ‚è‚Ì‚İ‚Ì‚Æ‚« */					
		set	@agstrQuery = 'SELECT DISTINCT'
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.”„ã“ú,'
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.“X•ÜCD,'
		set	@agstrQuery = @agstrQuery + ' M_“X•Ü.“X•Ü–¼Ì,'
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†,'

		IF @agintKingaku = 1
		BEGIN
			/* –{•”‹N“® */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz,0),'
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz,0),'
		END
		ELSE
		BEGIN
			/* “X•Ü‹N“® */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0),'
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0),'
		END

		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.“`•[‹æ•ª,'
		set	@agstrQuery = @agstrQuery + ' CASE WHEN (S_”„ã“`•[HF.”­’“ú='''' OR S_”„ã“`•[HF.”­’“ú IS NULL)'
		set	@agstrQuery = @agstrQuery + '      AND S_”„ã“`•[HF.d“üæŠé‹Æ“`•[”Ô†<>0 THEN convert(varchar,S_”„ã“`•[HF.d“üæŠé‹Æ“`•[”Ô†) ELSE '''' END, '
		set	@agstrQuery = @agstrQuery + ' M_Šé‹Æd“üæ.d“üæ—ªÌ, '
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.d“üæCD, '
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.o‰×“ú, '
		set	@agstrQuery = @agstrQuery + ' CHK_d“ü.Šé‹ÆCD, '
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.Šé‹ÆCD, '
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.¸Zd“ü“ú, '
		set	@agstrQuery = @agstrQuery + ' CASE WHEN (CHK_d“ü.Šé‹ÆCD IS NOT NULL AND S_d“ü“`•[HF.¸Zd“ü“ú IS NULL) THEN 1 ELSE 0 END, '
		set	@agstrQuery = @agstrQuery + ' CASE WHEN (CHK_d“ü.Šé‹ÆCD IS NOT NULL AND S_d“ü“`•[HF.¸Zd“ü“ú IS NULL) OR (CHK_d“ü.Šé‹ÆCD IS NULL) '
		set	@agstrQuery = @agstrQuery + '    THEN S_”„ã“`•[HF.”„ã“ú ELSE S_d“ü“`•[HF.¸Zd“ü“ú END AS ƒ\[ƒg“ú, '
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.”„ã“ú, '
		set	@agstrQuery = @agstrQuery + ' CHK_d“ü.¸Zd“ü“ú, '
		set	@agstrQuery = @agstrQuery + ' MŠé‹Æ.Šé‹Æ—ªÌ, '
		set	@agstrQuery = @agstrQuery + ' MŠé‹Æ.Šé‹ÆCD, '

		IF @agintKingaku = 1
		BEGIN
			/* –{•”‹N“® */

			/* o‰×Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* o‰×Á”ïÅ */
            set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Á”ïÅ */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ·ˆÙÅ”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0)),'
			/* ·ˆÙÁ”ïÅ */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0))'
		END
		ELSE
		BEGIN
			/* “X•Ü‹N“® */

			/* o‰×Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* o‰×Á”ïÅ */
            set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Á”ïÅ */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ·ˆÙÅ”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0)),'
			/* ·ˆÙÁ”ïÅ */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0))'
		END

		set	@agstrQuery = @agstrQuery + ' FROM'
		IF @agstrProcID = 'GKF120'
		BEGIN
			/* GKF120‹N“® */
			set	@agstrQuery = @agstrQuery + ' (S_”„ã“`•[HF'
		END
		ELSE
		BEGIN
			/* GKF122‹N“® */
			set	@agstrQuery = @agstrQuery + ' ( ( SELECT T”„ã.* '
			set	@agstrQuery = @agstrQuery + '     FROM ( SELECT * '
			set	@agstrQuery = @agstrQuery + '            FROM   S_”„ã“`•[HF WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '            WHERE  Šé‹ÆCD IN ( SELECT MŠé‹Æ.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    MŠé‹Æ.Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' '
			set	@agstrQuery = @agstrQuery + '                               UNION '
			set	@agstrQuery = @agstrQuery + '                               SELECT MŠé‹Æ.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD      = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    M“X•Ü.FC»Ş°Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' ) '
			set	@agstrQuery = @agstrQuery + '          ) T”„ã INNER JOIN ( SELECT MŠé‹Æ.Šé‹ÆCD, '
			set	@agstrQuery = @agstrQuery + '                                      M“X•Ü.“X•ÜCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    MŠé‹Æ.Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' '
			set	@agstrQuery = @agstrQuery + '                               UNION '
			set	@agstrQuery = @agstrQuery + '                               SELECT MŠé‹Æ.Šé‹ÆCD, '
			set	@agstrQuery = @agstrQuery + '                                      M“X•Ü.“X•ÜCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD      = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    M“X•Ü.FC»Ş°Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' ) TŠé‹Æ“X•Ü '
			set	@agstrQuery = @agstrQuery + '                  ON  T”„ã.Šé‹ÆCD = TŠé‹Æ“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                  AND T”„ã.“X•ÜCD = TŠé‹Æ“X•Ü.“X•ÜCD '
			set	@agstrQuery = @agstrQuery + '   ) S_”„ã“`•[HF '
		END
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_Šé‹Æd“üæ WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹ÆCD = M_Šé‹Æd“üæ.Šé‹ÆCD) AND'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.d“üæCD = M_Šé‹Æd“üæ.d“üæCD) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_d“ü“`•[HF WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹ÆCD = S_d“ü“`•[HF.Šé‹ÆCD) AND'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.d“üæCD = S_d“ü“`•[HF.d“üæCD) AND'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†) AND '
		set	@agstrQuery = @agstrQuery + '    (CASE WHEN (M_Šé‹Æd“üæ.’÷“ú >= RIGHT(S_”„ã“`•[HF.”„ã“ú,2))'
		set	@agstrQuery = @agstrQuery + '    THEN LEFT(S_”„ã“`•[HF.”„ã“ú,7)'
		set	@agstrQuery = @agstrQuery + '    ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_”„ã“`•[HF.”„ã“ú),111),7) END ='
		set	@agstrQuery = @agstrQuery + '    CASE WHEN (M_Šé‹Æd“üæ.’÷“ú >= RIGHT(S_d“ü“`•[HF.¸Zd“ü“ú,2))'
		set	@agstrQuery = @agstrQuery + '    THEN LEFT(S_d“ü“`•[HF.¸Zd“ü“ú,7)'
		set	@agstrQuery = @agstrQuery + '    ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_d“ü“`•[HF.¸Zd“ü“ú),111),7) END))'
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_“X•Ü WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD) AND'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.“X•ÜCD = M_“X•Ü.“X•ÜCD) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_ºİÄÛ°Ù ON M_ºİÄÛ°Ù.ID = 1 '

		IF @aglngTenpoCd <> 0
		BEGIN
			/* “X•Üw’è—L‚è */
			set @agstrQuery = @agstrQuery + ' AND M_“X•Ü.“X•ÜCD = ' + convert(varchar, @aglngTenpoCd)
		END

		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_d“üæ WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.d“üæCD = M_d“üæ.d“üæCD) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_d“ü“`•[HF CHK_d“ü WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹ÆCD = CHK_d“ü.Šé‹ÆCD) AND'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = CHK_d“ü.Šé‹Æ“`•[”Ô†) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_Šé‹Æ MŠé‹Æ WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹ÆCD = MŠé‹Æ.Šé‹ÆCD) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_”„ã“`•[»ÌŞHF WITH(NOLOCK) ON'
        set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[»ÌŞHF.Šé‹ÆCD) AND '
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[»ÌŞHF.Šé‹Æ“`•[”Ô†) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_d“ü“`•[»ÌŞHF WITH(NOLOCK) ON'
        set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹ÆCD = S_d“ü“`•[»ÌŞHF.Šé‹ÆCD) AND '
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_d“ü“`•[»ÌŞHF.Šé‹Æ“`•[”Ô†) '

		set	@agstrQuery = @agstrQuery + 'WHERE ((S_”„ã“`•[HF.”„ã“ú BETWEEN ''' + @agstrNouhinbiF + ''' AND ''' + @agstrNouhinbiT + ''')'
		IF @agintKigyoCd <> 0
			set	@agstrQuery = @agstrQuery + '  AND  (S_”„ã“`•[HF.Šé‹ÆCD=' + convert(varchar,@agintKigyoCd) + ')'

		IF @agintSiiresakiCd <> 0
			set	@agstrQuery = @agstrQuery + '  AND  (S_”„ã“`•[HF.d“üæCD=' + convert(varchar,@agintSiiresakiCd) +')'

		/* ·Šz—L–³ƒ`ƒFƒbƒN */
		IF  @agintFlg = 1
			IF @agintKingaku = 1
			BEGIN
				/* –{•”‹N“® */
				set	@agstrQuery = @agstrQuery + ' AND CASE WHEN dbo.fn_GetGetsudo(S_”„ã“`•[HF.”„ã“ú, IsNull(M_Šé‹Æd“üæ.’÷“ú, MŠé‹Æ.’÷“ú), 1) < LEFT(M_ºİÄÛ°Ù.ŒyŒ¸Å—¦ŠJn“ú, 7) '
			    set	@agstrQuery = @agstrQuery + ' THEN CASE WHEN (IsNull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz, 0) - IsNull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz, 0)) <> 0 THEN 1 ELSE 0 END '
				set	@agstrQuery = @agstrQuery + ' ELSE CASE WHEN EXISTS (SELECT ''X'' FROM S_ˆáZ“`•[–¾× WHERE Šé‹ÆCD=S_”„ã“`•[HF.Šé‹ÆCD AND Šé‹Æ“`•[”Ô†=S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†) THEN 1 ELSE 0 END '
                set	@agstrQuery = @agstrQuery + ' END = 1 '

			END
			ELSE
			BEGIN
				/* “X•Ü‹N“® */
				set	@agstrQuery = @agstrQuery + ' AND CASE WHEN dbo.fn_GetGetsudo(S_”„ã“`•[HF.”„ã“ú, IsNull(M_Šé‹Æd“üæ.’÷“ú, MŠé‹Æ.’÷“ú), 1) < LEFT(M_ºİÄÛ°Ù.ŒyŒ¸Å—¦ŠJn“ú, 7) '
			    set	@agstrQuery = @agstrQuery + ' THEN CASE WHEN (IsNull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz, 0) - IsNull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz, 0)) <> 0 THEN 1 ELSE 0 END '
				set	@agstrQuery = @agstrQuery + ' ELSE CASE WHEN EXISTS (SELECT ''X'' FROM S_ˆáZ“`•[–¾× WHERE Šé‹ÆCD=S_”„ã“`•[HF.Šé‹ÆCD AND Šé‹Æ“`•[”Ô†=S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†) THEN 1 ELSE 0 END '
                set	@agstrQuery = @agstrQuery + ' END = 1 '

			END
		IF  @agintFlg = 2
			set	@agstrQuery = @agstrQuery + '  AND  (S_”„ã“`•[HF.”­’“ú='''' OR  S_d“ü“`•[HF.”­’“ú='''')'

		set	@agstrQuery = @agstrQuery + '  AND  (S_”„ã“`•[HF.x•¥‹æ•ª=0)) '
		set	@agstrQuery = @agstrQuery + '  AND  (M_d“üæ.”­’‹æ•ª<3) '

		IF @aglngTenpoCd <> 0
		BEGIN
			/* “X•Üw’è—L‚è */
			set @agstrQuery = @agstrQuery + ' AND S_”„ã“`•[HF.“X•ÜCD = ' + convert(varchar, @aglngTenpoCd)
		END

		set	@agstrQuery = @agstrQuery + 'UNION '
		set	@agstrQuery = @agstrQuery + 'SELECT DISTINCT'
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.”„ã“ú,'
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.“X•ÜCD,'
		set	@agstrQuery = @agstrQuery + ' M_“X•Ü.“X•Ü–¼Ì,'
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†,'

		IF @agintKingaku = 1
		BEGIN
			/* –{•”‹N“® */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz,0),'
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz,0),'
		END
		ELSE
		BEGIN
			/* “X•Ü‹N“® */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0),'
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0),'
		END

		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.“`•[‹æ•ª,'
		set	@agstrQuery = @agstrQuery + ' CASE WHEN (S_”„ã“`•[HF.”­’“ú='''' OR S_”„ã“`•[HF.”­’“ú IS NULL) '
		set	@agstrQuery = @agstrQuery + '      AND S_”„ã“`•[HF.d“üæŠé‹Æ“`•[”Ô†<>0 THEN convert(varchar,S_”„ã“`•[HF.d“üæŠé‹Æ“`•[”Ô†) ELSE '''' END, '
		set	@agstrQuery = @agstrQuery + ' M_Šé‹Æd“üæ.d“üæ—ªÌ, '
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.d“üæCD, '
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.d“ü“ú, '
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.Šé‹ÆCD, '
		set	@agstrQuery = @agstrQuery + ' CHK_”„ã.Šé‹ÆCD, '
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.¸Zd“ü“ú, '
		set	@agstrQuery = @agstrQuery + ' CASE WHEN (CHK_”„ã.Šé‹ÆCD IS NOT NULL AND S_”„ã“`•[HF.”„ã“ú IS NULL) THEN 1 ELSE 0 END, '
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.¸Zd“ü“ú AS ƒ\[ƒg“ú, '
		set	@agstrQuery = @agstrQuery + ' CHK_”„ã.”„ã“ú, '
		set	@agstrQuery = @agstrQuery + ' S_d“ü“`•[HF.¸Zd“ü“ú, '
		set	@agstrQuery = @agstrQuery + ' MŠé‹Æ.Šé‹Æ—ªÌ, '
		set	@agstrQuery = @agstrQuery + ' MŠé‹Æ.Šé‹ÆCD, '

		IF @agintKingaku = 1
		BEGIN
			/* –{•”‹N“® */

			/* o‰×Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* o‰×Á”ïÅ */
            set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Á”ïÅ */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ·ˆÙÅ”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0)),'
			/* ·ˆÙÁ”ïÅ */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“`•[“àÅÁ”ïÅ‹àŠz,0))'
		END
		ELSE
		BEGIN
			/* “X•Ü‹N“® */

			/* o‰×Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* o‰×Á”ïÅ */
            set	@agstrQuery = @agstrQuery + ' isnull(S_”„ã“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Å”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ”ƒŠ|Á”ïÅ */
			set	@agstrQuery = @agstrQuery + ' isnull(S_d“ü“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0),'
			/* ·ˆÙÅ”²‹àŠz */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz,0) - isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0)),'
			/* ·ˆÙÁ”ïÅ */
			set	@agstrQuery = @agstrQuery + ' (isnull(S_”„ã“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_”„ã“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0)) - (isnull(S_d“ü“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,0) + isnull(S_d“ü“`•[»ÌŞHF.“X•Ü“`•[“àÅÁ”ïÅ‹àŠz,0))'
		END

		set	@agstrQuery = @agstrQuery + ' FROM'
		IF @agstrProcID = 'GKF120'
		BEGIN
			/* GKF120‹N“® */
			set	@agstrQuery = @agstrQuery + ' (S_d“ü“`•[HF'
		END
		ELSE
		BEGIN
			/* GKF122‹N“® */
			set	@agstrQuery = @agstrQuery + ' ( ( SELECT Td“ü.* '
			set	@agstrQuery = @agstrQuery + '     FROM ( SELECT * '
			set	@agstrQuery = @agstrQuery + '            FROM   S_d“ü“`•[HF WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '            WHERE  Šé‹ÆCD IN ( SELECT MŠé‹Æ.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    MŠé‹Æ.Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' '
			set	@agstrQuery = @agstrQuery + '                               UNION '
			set	@agstrQuery = @agstrQuery + '                               SELECT MŠé‹Æ.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD      = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    M“X•Ü.FC»Ş°Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' ) '
			set	@agstrQuery = @agstrQuery + '          ) Td“ü INNER JOIN ( SELECT MŠé‹Æ.Šé‹ÆCD, '
			set	@agstrQuery = @agstrQuery + '                                      M“X•Ü.“X•ÜCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    MŠé‹Æ.Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' '
			set	@agstrQuery = @agstrQuery + '                               UNION '
			set	@agstrQuery = @agstrQuery + '                               SELECT MŠé‹Æ.Šé‹ÆCD, '
			set	@agstrQuery = @agstrQuery + '                                      M“X•Ü.“X•ÜCD '
			set	@agstrQuery = @agstrQuery + '                               FROM   M_Šé‹Æ MŠé‹Æ WITH(NOLOCK), '
			set	@agstrQuery = @agstrQuery + '                                      M_“X•Ü M“X•Ü WITH(NOLOCK) '
			set	@agstrQuery = @agstrQuery + '                               WHERE  MŠé‹Æ.Šé‹ÆCD      = M“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                               AND    M“X•Ü.FC»Ş°Šé‹ÆCD = ' + convert(varchar,@agintBaseKigyoCd) + ' ) TŠé‹Æ“X•Ü '
			set	@agstrQuery = @agstrQuery + '                  ON  Td“ü.Šé‹ÆCD = TŠé‹Æ“X•Ü.Šé‹ÆCD '
			set	@agstrQuery = @agstrQuery + '                  AND Td“ü.“X•ÜCD = TŠé‹Æ“X•Ü.“X•ÜCD '
			set	@agstrQuery = @agstrQuery + '   ) S_d“ü“`•[HF '
		END
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_Šé‹Æd“üæ WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹ÆCD = M_Šé‹Æd“üæ.Šé‹ÆCD) AND'
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.d“üæCD = M_Šé‹Æd“üæ.d“üæCD) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_”„ã“`•[HF WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹ÆCD = S_”„ã“`•[HF.Šé‹ÆCD) AND'
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.d“üæCD = S_”„ã“`•[HF.d“üæCD) AND '
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†) AND '
		set	@agstrQuery = @agstrQuery + '    (CASE WHEN (M_Šé‹Æd“üæ.’÷“ú >= RIGHT(S_d“ü“`•[HF.¸Zd“ü“ú,2)) '
		set	@agstrQuery = @agstrQuery + '        THEN LEFT(S_d“ü“`•[HF.¸Zd“ü“ú,7)'
		set	@agstrQuery = @agstrQuery + '        ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_d“ü“`•[HF.¸Zd“ü“ú),111),7) END = '
		set	@agstrQuery = @agstrQuery + '    CASE WHEN (M_Šé‹Æd“üæ.’÷“ú >= RIGHT(S_”„ã“`•[HF.”„ã“ú,2)) '
		set	@agstrQuery = @agstrQuery + '       THEN LEFT(S_”„ã“`•[HF.”„ã“ú,7)'
		set	@agstrQuery = @agstrQuery + '       ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_”„ã“`•[HF.”„ã“ú),111),7) END))'
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_“X•Ü WITH(NOLOCK) ON '
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.“X•ÜCD = M_“X•Ü.“X•ÜCD) AND '
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD) '

		IF @aglngTenpoCd <> 0
		BEGIN
			/* “X•Üw’è—L‚è */
			set @agstrQuery = @agstrQuery + ' AND M_“X•Ü.“X•ÜCD = ' + convert(varchar, @aglngTenpoCd)
		END

		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_d“üæ WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.d“üæCD = M_d“üæ.d“üæCD) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_”„ã“`•[HF CHK_”„ã WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (CHK_”„ã.Šé‹ÆCD = S_d“ü“`•[HF.Šé‹ÆCD) AND'
		set	@agstrQuery = @agstrQuery + '    (CHK_”„ã.Šé‹Æ“`•[”Ô† = S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_Šé‹Æ MŠé‹Æ WITH(NOLOCK) ON'
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹ÆCD = MŠé‹Æ.Šé‹ÆCD) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_”„ã“`•[»ÌŞHF WITH(NOLOCK) ON'
        set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[»ÌŞHF.Šé‹ÆCD) AND '
		set	@agstrQuery = @agstrQuery + '    (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[»ÌŞHF.Šé‹Æ“`•[”Ô†) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN S_d“ü“`•[»ÌŞHF WITH(NOLOCK) ON'
        set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹ÆCD = S_d“ü“`•[»ÌŞHF.Šé‹ÆCD) AND '
		set	@agstrQuery = @agstrQuery + '    (S_d“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_d“ü“`•[»ÌŞHF.Šé‹Æ“`•[”Ô†) '
		set	@agstrQuery = @agstrQuery + '  LEFT JOIN M_ºİÄÛ°Ù ON M_ºİÄÛ°Ù.ID = 1 '
		set	@agstrQuery = @agstrQuery + 'WHERE ((S_d“ü“`•[HF.¸Zd“ü“ú BETWEEN ''' + @agstrNouhinbiF + ''' AND ''' + @agstrNouhinbiT + ''')'
		IF @agintKigyoCd <> 0
			set	@agstrQuery = @agstrQuery + '  AND  (S_d“ü“`•[HF.Šé‹ÆCD= ' + convert(varchar,@agintKigyoCd) + ')'

		IF @agintSiiresakiCd <> 0
			set	@agstrQuery = @agstrQuery + '  AND  (S_d“ü“`•[HF.d“üæCD=' + convert(varchar,@agintSiiresakiCd) + ')'

		IF  @agintFlg = 1
			IF @agintKingaku = 1
			BEGIN
				/* –{•”‹N“® */
				set	@agstrQuery = @agstrQuery + ' AND CASE WHEN dbo.fn_GetGetsudo(S_d“ü“`•[HF.¸Zd“ü“ú, IsNull(M_Šé‹Æd“üæ.’÷“ú, MŠé‹Æ.’÷“ú), 1) < LEFT(M_ºİÄÛ°Ù.ŒyŒ¸Å—¦ŠJn“ú, 7) '
			    set	@agstrQuery = @agstrQuery + ' THEN CASE WHEN (IsNull(S_”„ã“`•[HF.“`•[‡Œv‹àŠz, 0) - IsNull(S_d“ü“`•[HF.“`•[‡Œv‹àŠz, 0)) <> 0 THEN 1 ELSE 0 END '
				set	@agstrQuery = @agstrQuery + ' ELSE CASE WHEN EXISTS (SELECT ''X'' FROM S_ˆáZ“`•[–¾× WHERE Šé‹ÆCD=S_d“ü“`•[HF.Šé‹ÆCD AND Šé‹Æ“`•[”Ô†=S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†) THEN 1 ELSE 0 END '
                set	@agstrQuery = @agstrQuery + ' END = 1 '
			END
			ELSE
			BEGIN
				/* “X•Ü‹N“® */
				set	@agstrQuery = @agstrQuery + ' AND CASE WHEN dbo.fn_GetGetsudo(S_d“ü“`•[HF.¸Zd“ü“ú, IsNull(M_Šé‹Æd“üæ.’÷“ú, MŠé‹Æ.’÷“ú), 1) < LEFT(M_ºİÄÛ°Ù.ŒyŒ¸Å—¦ŠJn“ú, 7) '
			    set	@agstrQuery = @agstrQuery + ' THEN CASE WHEN (IsNull(S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz, 0) - IsNull(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz, 0)) <> 0 THEN 1 ELSE 0 END '
				set	@agstrQuery = @agstrQuery + ' ELSE CASE WHEN EXISTS (SELECT ''X'' FROM S_ˆáZ“`•[–¾× WHERE Šé‹ÆCD=S_d“ü“`•[HF.Šé‹ÆCD AND Šé‹Æ“`•[”Ô†=S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†) THEN 1 ELSE 0 END '
                set	@agstrQuery = @agstrQuery + ' END = 1 '
			END

		IF  @agintFlg = 2
			set	@agstrQuery = @agstrQuery + '  AND  (S_”„ã“`•[HF.”­’“ú='''' OR  S_d“ü“`•[HF.”­’“ú='''')'

		set	@agstrQuery = @agstrQuery + '  AND  (S_d“ü“`•[HF.x•¥‹æ•ª=0)'
		set	@agstrQuery = @agstrQuery + '  AND  (S_d“ü“`•[HF.“`•[‹æ•ª<>2)) '
		set	@agstrQuery = @agstrQuery + '  AND  (M_d“üæ.”­’‹æ•ª<3) '

		IF @aglngTenpoCd <> 0
		BEGIN
			/* “X•Üw’è—L‚è */
			set @agstrQuery = @agstrQuery + ' AND S_d“ü“`•[HF.“X•ÜCD = ' + convert(varchar, @aglngTenpoCd)
		END

		set	@agstrQuery = @agstrQuery + 'ORDER BY '
		set	@agstrQuery = @agstrQuery + ' ƒ\[ƒg“ú,'
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.“X•ÜCD,'
		set	@agstrQuery = @agstrQuery + ' S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†'
	END

print @agstrQuery
	execute(@agstrQuery)




GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO



