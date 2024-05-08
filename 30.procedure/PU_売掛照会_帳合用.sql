set QUOTED_IDENTIFIER ON
GO
set ANSI_NULLS ON
GO

DROP PROCEDURE PU_■└┼|▐ф┴О_▓═█┤≈p
GO

/*│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥*/
/*   ┼ж░■√╪     : PU_■└┼|▐ф┴О_▓═█┤≈p                                                            */
/*   ▀@■\┼T≈v   : ■└┼|▐ф┴О(GUF010)┌л∙\▌╕ │╕▓═█┤┐┌│[┐h░Й≈p                                       */
/*   ┬Ь░■       : @agintKigyoCd      int               (IN):┼И▀ф┐R│[┐h                          */
/*              : @agintSiiresakiCd  varchar(8)    (IN):▌d⌠Э░Ф┐R│[┐h                            */
/*              : @agintSiiresakiEigyoCd int      (IN):▌d⌠Э░Ф┴c▀ф▐┼┐R│[┐h │╕9999 ┌м│u▒S┌д┌л┴c▀ф▐┼│v┌П▒I▒П */
/*              : @agstrNouhinbiF    varchar(10)  (IN):■[∙i⌠ЗFROM                               */
/*              : @agstrNouhinbiT    varchar(10)  (IN):■[∙i⌠ЗTO                                 */
/*              : @agstrNouhinbiT    varchar(10)  (IN):█╥┼z┌═┌Х┌л┌щ┌╘│A┌╥┌в┌д┌╘│H               */
/*              : @agstrKingakhyoji  varchar(10)  (IN):▀Ю┼z∙\▌╕▀Ф∙╙│H                           */
/*   √ъ┌Х▓l     : √Ё┌╣                                                                          */
/*   ■У█l       : PU_■└┼|▐ф┴О┌П▄Ё┌и█Л░╛│i▐C░Ё┌л█ш┌м⌠╞┼З┌П┌ф┌И▌√│j                               */
/*   █X░V≈ ≈П   : 2024/03/18 Rev 24.3.18 V2A9-861 ┐g│[┐z│[≈l■┐┼|┐V┐X┐e┐─│i2▌÷┐t┐F│[┐Y│j│is-1263│j ┐┼┐┼│[┐X▄Ц▐C░Ё by ≈И√ь */
/*              : 2024/05/08 Rev 24.5.8 │y∙ш▌Г▒н┴·│z■└┼|▐ф█┤┌е┌л⌠Ю∙■┐G┐┴│[ (help-11557) by ▒╨▌R */
/*│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥│≥*/


CREATE PROCEDURE PU_■└┼|▐ф┴О_▓═█┤≈p 
    @agintKigyoCdF int,               /* ┼И▀ф┐R│[┐h */
    @agintKigyoCdT int,               /* ┼И▀ф┐R│[┐h */
    @agintSiiresakiCd int,            /* ▌d⌠Э░Ф┐R│[┐h */
    @agintSiiresakiEigyoCd int,       /* ▒I▒П┴c▀ф▐┼┐R│[┐h */
    @agstrNouhinbiF varchar(10),      /* ■[∙i⌠ЗFROM */
    @agstrNouhinbiT varchar(10),      /* ■[∙i⌠ЗTO */
    @agintFlg int ,                   /* █╥┼z┌═┌Х┌л┌щ┌╘│A┌╥┌в┌д┌╘│H */
    @agintKingakhyoji int             /* ▀Ю┼z∙\▌╕▀Ф∙╙ */
AS 

IF @agintFlg = 1
    BEGIN
        /* █╥┼z┌═┌Х┌л┌щ┌л┌ф┌╚ */
        IF @agintKingakhyoji = 1
            /* √{∙■▀Ю┼z∙\▌╕ */
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                       AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0
                       THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_■└▐Ц⌠`∙[HF.▐o┴в⌠З 
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD
                 , CHK_▌d⌠Э.┼И▀фCD 
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_▌d⌠Э.┼И▀фCD IS NOT NULL AND S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З AS ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , CHK_▌d⌠Э.░╦▌Z▌d⌠Э⌠З
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
         , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
				 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
				 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
				 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_■└▐Ц⌠`∙[HF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_■└▐Ц⌠`∙[HF.⌠X∙эCD
			   LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                   M_┼И▀ф▌d⌠Э░Ф
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT LOOP JOIN
                   S_▌d⌠Э⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                         THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                                THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7) END)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			  LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT LOOP JOIN
                   S_▌d⌠Э⌠`∙[HF CHK_▌d⌠Э
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = CHK_▌d⌠Э.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = CHK_▌d⌠Э.┼И▀ф⌠`∙[■т█├) 
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
              LEFT JOIN M_╨щдш╟ы
                ON M_╨щдш╟ы.ID = 1
               /*
               ▓═█┤┐┌│[┐h┌х┌л┌е┐█┐O┐C┐⌠▌d⌠Э░Ф┌╙▓═█┤▌d⌠Э░Ф┌л⌠`∙[┌л┌щ┌П▓┼▐o┌╥┌И
               */
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З BETWEEN @agstrNouhinbiF  AND  @agstrNouhinbiT )
			   AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT)
			   AND CASE WHEN dbo.fn_GetGetsudo(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З, IsNull(M_┼И▀ф▌d⌠Э░Ф.▓В⌠З, M_┼И▀ф.▓В⌠З), 1) < LEFT(M_╨щдш╟ы.▄y▄╦░е≈╕┼J▌n⌠З, 7)
			            THEN CASE WHEN (IsNull(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z, 0) - IsNull(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z, 0)) <> 0 THEN 1 ELSE 0 END
						ELSE CASE WHEN EXISTS (SELECT 'X' FROM S_┬А▌Z⌠`∙[√╬█в WHERE ┼И▀фCD=S_■└▐Ц⌠`∙[HF.┼И▀фCD AND ┼И▀ф⌠`∙[■т█├=S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├) THEN 1 ELSE 0 END
                    END = 1
			   AND (S_■└▐Ц⌠`∙[HF.▌x∙╔▀Ф∙╙=0)

             UNION
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                   AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0 THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_▌d⌠Э⌠`∙[HF.▌d⌠Э⌠З  
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD 
                 , CHK_■└▐Ц.┼И▀фCD
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) OR (CHK_■└▐Ц.┼И▀фCD IS NULL) 
                      THEN S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З ELSE S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З END AS ┐\│[┐g⌠З
                 , CHK_■└▐Ц.■└▐Ц⌠З 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
                 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
                 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_▌d⌠Э⌠`∙[HF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
              LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
                ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
               AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                    M_┼И▀ф▌d⌠Э░Ф
                ON (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT JOIN
                    S_■└▐Ц⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                         THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                                THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7) END)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			   LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                   S_■└▐Ц⌠`∙[HF CHK_■└▐Ц
                ON (CHK_■└▐Ц.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (CHK_■└▐Ц.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├) 
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
              LEFT JOIN M_╨щдш╟ы
                ON M_╨щдш╟ы.ID = 1
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З BETWEEN @agstrNouhinbiF  AND  @agstrNouhinbiT )
			   AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT)
			   AND (S_▌d⌠Э⌠`∙[HF.▌x∙╔▀Ф∙╙=0)
			   AND (S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙<>2)
			   AND CASE WHEN dbo.fn_GetGetsudo(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З, IsNull(M_┼И▀ф▌d⌠Э░Ф.▓В⌠З, M_┼И▀ф.▓В⌠З), 1) < LEFT(M_╨щдш╟ы.▄y▄╦░е≈╕┼J▌n⌠З, 7)
			            THEN CASE WHEN (IsNull(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z, 0) - IsNull(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z, 0)) <> 0 THEN 1 ELSE 0 END
						ELSE CASE WHEN EXISTS (SELECT 'X' FROM S_┬А▌Z⌠`∙[√╬█в WHERE ┼И▀фCD=S_▌d⌠Э⌠`∙[HF.┼И▀фCD AND ┼И▀ф⌠`∙[■т█├=S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├) THEN 1 ELSE 0 END
                        END = 1
             ORDER BY 
                   ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
		    OPTION (RECOMPILE)
        
        ELSE
            /* ⌠X∙э▀Ю┼z∙\▌╕ */
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                       AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0
                       THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_■└▐Ц⌠`∙[HF.▐o┴в⌠З 
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD
                 , CHK_▌d⌠Э.┼И▀фCD 
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_▌d⌠Э.┼И▀фCD IS NOT NULL AND S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З AS ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , CHK_▌d⌠Э.░╦▌Z▌d⌠Э⌠З 
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
                 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
                 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_■└▐Ц⌠`∙[HF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_■└▐Ц⌠`∙[HF.⌠X∙эCD
			  LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                    M_┼И▀ф▌d⌠Э░Ф
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT LOOP JOIN
                    S_▌d⌠Э⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                         THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                                THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7) END)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			  LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT LOOP JOIN
                   S_▌d⌠Э⌠`∙[HF CHK_▌d⌠Э
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = CHK_▌d⌠Э.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = CHK_▌d⌠Э.┼И▀ф⌠`∙[■т█├) 
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
              LEFT JOIN M_╨щдш╟ы
                ON M_╨щдш╟ы.ID = 1
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З BETWEEN @agstrNouhinbiF  AND  @agstrNouhinbiT )
			   AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT)
			   AND (S_■└▐Ц⌠`∙[HF.▌x∙╔▀Ф∙╙=0)
			   AND CASE WHEN dbo.fn_GetGetsudo(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З, IsNull(M_┼И▀ф▌d⌠Э░Ф.▓В⌠З, M_┼И▀ф.▓В⌠З), 1) < LEFT(M_╨щдш╟ы.▄y▄╦░е≈╕┼J▌n⌠З, 7)
			            THEN CASE WHEN (IsNull(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z, 0) - IsNull(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z, 0)) <> 0 THEN 1 ELSE 0 END
						ELSE CASE WHEN EXISTS (SELECT 'X' FROM S_┬А▌Z⌠`∙[√╬█в WHERE ┼И▀фCD=S_■└▐Ц⌠`∙[HF.┼И▀фCD AND ┼И▀ф⌠`∙[■т█├=S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├) THEN 1 ELSE 0 END
                    END = 1

             UNION 
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                   AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0 THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_▌d⌠Э⌠`∙[HF.▌d⌠Э⌠З  
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD 
                 , CHK_■└▐Ц.┼И▀фCD
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) OR (CHK_■└▐Ц.┼И▀фCD IS NULL) 
                      THEN S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З ELSE S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З END AS ┐\│[┐g⌠З
                 , CHK_■└▐Ц.■└▐Ц⌠З 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
				 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
				 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
				 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_▌d⌠Э⌠`∙[HF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
			  LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                    M_┼И▀ф▌d⌠Э░Ф
                ON (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT LOOP JOIN
                   S_■└▐Ц⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                         THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                                THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7) END)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			  LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT LOOP JOIN
                   S_■└▐Ц⌠`∙[HF CHK_■└▐Ц
                ON (CHK_■└▐Ц.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (CHK_■└▐Ц.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├) 
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
              LEFT JOIN M_╨щдш╟ы
                ON M_╨щдш╟ы.ID = 1
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З BETWEEN @agstrNouhinbiF  AND  @agstrNouhinbiT )
			   AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT)
			   AND (S_▌d⌠Э⌠`∙[HF.▌x∙╔▀Ф∙╙=0)
			   AND (S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙<>2)
			   AND CASE WHEN dbo.fn_GetGetsudo(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З, IsNull(M_┼И▀ф▌d⌠Э░Ф.▓В⌠З, M_┼И▀ф.▓В⌠З), 1) < LEFT(M_╨щдш╟ы.▄y▄╦░е≈╕┼J▌n⌠З, 7)
			            THEN CASE WHEN (IsNull(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z, 0) - IsNull(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z, 0)) <> 0 THEN 1 ELSE 0 END
						ELSE CASE WHEN EXISTS (SELECT 'X' FROM S_┬А▌Z⌠`∙[√╬█в WHERE ┼И▀фCD=S_▌d⌠Э⌠`∙[HF.┼И▀фCD AND ┼И▀ф⌠`∙[■т█├=S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├) THEN 1 ELSE 0 END
                    END = 1
             ORDER BY 
                   ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
			OPTION (RECOMPILE)

    END
ELSE
    BEGIN
        /* ▒S⌠`∙[┌л┌ф┌╚ */
        IF @agintKingakhyoji = 1
            /* √{∙■▀Ю┼z∙\▌╕ */
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                        AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0
                        THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_■└▐Ц⌠`∙[HF.▐o┴в⌠З  
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD
                 , CHK_▌d⌠Э.┼И▀фCD
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_▌d⌠Э.┼И▀фCD IS NOT NULL AND S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З AS ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , CHK_▌d⌠Э.░╦▌Z▌d⌠Э⌠З 
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
                 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
                 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_■└▐Ц⌠`∙[HF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_■└▐Ц⌠`∙[HF.⌠X∙эCD
			  LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                    M_┼И▀ф▌d⌠Э░Ф
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT LOOP JOIN
                   S_▌d⌠Э⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                         THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                                THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7) END)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			  LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT LOOP JOIN
                   S_▌d⌠Э⌠`∙[HF CHK_▌d⌠Э
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = CHK_▌d⌠Э.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = CHK_▌d⌠Э.┼И▀ф⌠`∙[■т█├)
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З BETWEEN @agstrNouhinbiF AND @agstrNouhinbiT)
			   AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT)
			   AND (S_■└▐Ц⌠`∙[HF.▌x∙╔▀Ф∙╙=0)

             UNION 
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                        AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0
                        THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_▌d⌠Э⌠`∙[HF.▌d⌠Э⌠З  
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD
                 , CHK_■└▐Ц.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) OR (CHK_■└▐Ц.┼И▀фCD IS NULL) 
                      THEN S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З ELSE S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З END AS ┐\│[┐g⌠З
                 , CHK_■└▐Ц.■└▐Ц⌠З 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
                 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
                 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_▌d⌠Э⌠`∙[HF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
			  LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                   M_┼И▀ф▌d⌠Э░Ф
                ON (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT JOIN
                   S_■└▐Ц⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                         THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                                THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7) END)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			  LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                   S_■└▐Ц⌠`∙[HF CHK_■└▐Ц
                ON (CHK_■└▐Ц.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (CHK_■└▐Ц.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├) 
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З BETWEEN @agstrNouhinbiF  AND  @agstrNouhinbiT )
			   AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT )
			   AND (S_▌d⌠Э⌠`∙[HF.▌x∙╔▀Ф∙╙=0)
			   AND (S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙<>2)
             ORDER BY 
                   ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
            OPTION (RECOMPILE)
            
        ELSE
            /* ⌠X∙э▀Ю┼z∙\▌╕ */
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                        AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0
                        THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_■└▐Ц⌠`∙[HF.▐o┴в⌠З  
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD
                 , CHK_▌d⌠Э.┼И▀фCD
                 , S_■└▐Ц⌠`∙[HF.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_▌d⌠Э.┼И▀фCD IS NOT NULL AND S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З AS ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , CHK_▌d⌠Э.░╦▌Z▌d⌠Э⌠З 
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
                 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
                 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
                 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_■└▐Ц⌠`∙[HF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_■└▐Ц⌠`∙[HF.⌠X∙эCD

			  LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                   M_┼И▀ф▌d⌠Э░Ф
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT LOOP JOIN
                   S_▌d⌠Э⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                         THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                                THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7) END)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			  LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT LOOP JOIN
                   S_▌d⌠Э⌠`∙[HF CHK_▌d⌠Э
                ON (S_■└▐Ц⌠`∙[HF.┼И▀фCD = CHK_▌d⌠Э.┼И▀фCD)
               AND (S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = CHK_▌d⌠Э.┼И▀ф⌠`∙[■т█├)
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З BETWEEN @agstrNouhinbiF  AND  @agstrNouhinbiT )
			   AND (S_■└▐Ц⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT)
			   AND (S_■└▐Ц⌠`∙[HF.▌x∙╔▀Ф∙╙=0)

             UNION 
            SELECT DISTINCT
                   S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З
                 , S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
                 , M_⌠X∙э.⌠X∙э√╪▐л
                 , S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├
                 , isnull(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , isnull(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0)
                 , S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙
                 , CASE WHEN (S_■└▐Ц⌠`∙[HF.■╜▓█⌠З='' OR S_■└▐Ц⌠`∙[HF.■╜▓█⌠З IS NULL)
                        AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├<>0
                        THEN convert(varchar,S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├) ELSE '' END
                 , S_▌d⌠Э⌠`∙[HF.▌d⌠Э⌠З  
                 , M_┼И▀ф.┼И▀ф≈╙▐л 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.┼И▀фCD
                 , CHK_■└▐Ц.┼И▀фCD 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) 
                      THEN 1 ELSE 0 END
                 , CASE WHEN (CHK_■└▐Ц.┼И▀фCD IS NOT NULL AND S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З IS NULL) OR (CHK_■└▐Ц.┼И▀фCD IS NULL) 
                      THEN S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З ELSE S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З END AS ┐\│[┐g⌠З
                 , CHK_■└▐Ц.■└▐Ц⌠З 
                 , S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З
                 , ISNULL(M_┼И▀ф▌d⌠Э░Ф.⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙, 0) AS ⌠X∙э▌d⌠Э▓P┴©░щ▓Х▀Ф∙╙
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z,0) - ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , (ISNULL(S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_■└▐Ц⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0)) - (ISNULL(S_▌d⌠Э⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,0) + ISNULL(S_▌d⌠Э⌠`∙[╩лчHF.⌠X∙э⌠`∙[⌠Ю░е▐а■О░е▀Ю┼z,0))
				 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD) AS ▌С▓█▌d⌠Э░ФCD
				 , IsNull(S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD, S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD) AS ▌С▓█┴c▀ф▐┼CD
				 , M_▌d⌠Э░Ф.▌d⌠Э░Ф≈╙▐л AS ▌С▓█▌d⌠Э░Ф√╪
				 , IsNull(M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼≈╙▐л, '') AS ▌С▓█┴c▀ф▐┼√╪
			  FROM S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF
			  LEFT JOIN
			       S_▌d⌠Э⌠`∙[HF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.┼И▀ф⌠`∙[■т█├
			  LEFT JOIN
			       M_┼И▀ф
			    ON M_┼И▀ф.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			  LEFT JOIN
			       M_⌠X∙э
			    ON M_⌠X∙э.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD
			   AND M_⌠X∙э.⌠X∙эCD = S_▌d⌠Э⌠`∙[HF.⌠X∙эCD
			  LEFT JOIN S_▌d⌠Э⌠`∙[╩лчHF 
			    ON S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀фCD
			   AND S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT JOIN
                   M_┼И▀ф▌d⌠Э░Ф
                ON (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = M_┼И▀ф▌d⌠Э░Ф.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = M_┼И▀ф▌d⌠Э░Ф.▌d⌠Э░ФCD)
              LEFT LOOP JOIN
                   S_■└▐Ц⌠`∙[HF
                ON (CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,2)) 
                         THEN LEFT(S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З,7)
                         ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З),111),7)
                     END = CASE WHEN (M_┼И▀ф▌d⌠Э░Ф.▓В⌠З >= RIGHT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,2)) 
                                THEN LEFT(S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,7)
                                ELSE LEFT(CONVERT(varchar,DATEADD(mm,1,S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З),111),7) END)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[HF.┼И▀фCD)
               AND (S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD = S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD)
               AND (S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├)
			  LEFT JOIN S_■└▐Ц⌠`∙[╩лчHF 
			    ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = S_■└▐Ц⌠`∙[╩лчHF.┼И▀фCD
			   AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├ = S_■└▐Ц⌠`∙[╩лчHF.┼И▀ф⌠`∙[■т█├
              LEFT LOOP JOIN
                   S_■└▐Ц⌠`∙[HF CHK_■└▐Ц
                ON (CHK_■└▐Ц.┼И▀фCD = S_▌d⌠Э⌠`∙[HF.┼И▀фCD)
               AND (CHK_■└▐Ц.┼И▀ф⌠`∙[■т█├ = S_▌d⌠Э⌠`∙[HF.┼И▀ф⌠`∙[■т█├) 
              LEFT JOIN M_▌d⌠Э░Ф 
                ON M_▌d⌠Э░Ф.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD
              LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ 
                ON M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░ФCD 
               AND M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD = S_▌d⌠Э⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD
			 WHERE IsNull(S_д╟н╟■╜▓█⌠`∙[∙t┴а▐Н∙ЯHF.▓═█┤▌d⌠Э░ФCD, 0) = @agintSiiresakiCd
			   AND (S_▌d⌠Э⌠`∙[HF.░╦▌Z▌d⌠Э⌠З BETWEEN @agstrNouhinbiF  AND  @agstrNouhinbiT )
			   AND (S_▌d⌠Э⌠`∙[HF.┼И▀фCD BETWEEN @agintKigyoCdF AND @agintKigyoCdT )
			   AND (S_▌d⌠Э⌠`∙[HF.▌x∙╔▀Ф∙╙=0)
			   AND (S_▌d⌠Э⌠`∙[HF.⌠`∙[▀Ф∙╙<>2)
             ORDER BY 
                   ┐\│[┐g⌠З
                 , S_■└▐Ц⌠`∙[HF.⌠X∙эCD
                 , S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├
            OPTION (RECOMPILE)
    END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
