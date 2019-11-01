if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_”ƒŠ|–¾×Æ‡]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_”ƒŠ|–¾×Æ‡]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


/*™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™*/
/*   ŠÖ”–¼	  : PK_”ƒŠ|–¾×Æ‡						              	          */
/*   ”Å”	  : 001								              	          */
/*   ‹@”\ŠT—v	  : ”ƒŠ|–¾×Æ‰ï(GKF130)‚Ì•\Ž¦	     	                                  	          */
/*   ˆø”         : @agintKigyoCd int		          (IN):Šé‹ÆƒR[ƒh		              		*/
/*		    @agintDenpyoNo int		(IN):“`•[”Ô†   	              		*/
/*		    @agintSiiresakiCd int		(IN):Žd“üæƒR[ƒh   	              		*/
/*   –ß‚è’l	  : –³‚µ								              		*/
/*   ”õl									              		*/
/*   XV—š—ð  : 2001/04/13		Ver001	by —Ñ“c	              		*/
/*   XV—š—ð  : 2002/04/04	”­’’PˆÊ‚©‚ç’P‰¿’PˆÊ‚ÉC³ by ‹{é              		*/
/*             : 2005/11/22 “X•Ü‹N“®Žž‚Ì‹àŠz•\Ž¦“à—e‚Ì•ÏX‚É‘Î‰ž by ˆÀ”{        */
/*™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™™*/

CREATE  PROCEDURE PK_”ƒŠ|–¾×Æ‡
	@agintKigyoCd int,
	@agintDenpyoNo int,
	@agintSiiresakiCd int,
	@agintTenpoCd int,
	@agintTenpoKbn int

AS

SET NoCount ON


SELECT 
		”„ã“`•[F.Šé‹ÆHÞCD, 
		VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞ–¼Ì, 
		CASE
			WHEN (VM_Šé‹Æ“X•ÜHÞ.Žd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.‹KŠi
			WHEN (VM_Šé‹Æ“X•ÜHÞ.VŽd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.V‹KŠi
			ELSE NULL
			END,
		CASE
			WHEN (VM_Šé‹Æ“X•ÜHÞ.Žd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.”­’“ü”
			WHEN (VM_Šé‹Æ“X•ÜHÞ.VŽd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.V”­’“ü”
			ELSE NULL
		END,
		”„ã“`•[F.”„ã”—Ê, 
		Žd“ü“`•[F.Žd“ü”—Ê, 
		M_’PˆÊ.’PˆÊ–¼Ì, 
		”„ã“`•[F.”„ã’P‰¿, 
		Žd“ü“`•[F.Žd“ü’P‰¿, 
		”„ã“`•[F.”„ã‹àŠz,
		Žd“ü“`•[F.Žd“ü‹àŠz,
		”„ã“`•[F.s”Ô†,
		”„ã“`•[F.Šé‹Æ“`•[”Ô†,
		”„ã“`•[F.“`•[‹æ•ª

FROM ((SELECT 
		S_”„ã“`•[HF.Šé‹ÆCD, 
		S_”„ã“`•[HF.“X•ÜCD, 
		S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†, 
		S_”„ã“`•[MF.s”Ô†, 
		S_”„ã“`•[MF.Šé‹ÆHÞCD, 
		S_”„ã“`•[HF.Žd“üæCD, 
		S_”„ã“`•[MF.”„ã”—Ê, 
		CASE WHEN @agintTenpoKbn = 3 THEN S_”„ã“`•[MF.”„ã’P‰¿ ELSE S_”„ã“`•[MF.“X•Ü”„ã’P‰¿ END AS ”„ã’P‰¿,
		CASE WHEN @agintTenpoKbn = 3 THEN S_”„ã“`•[MF.”„ã‹àŠz ELSE S_”„ã“`•[MF.“X•Ü”„ã‹àŠz END AS ”„ã‹àŠz,
--		S_”„ã“`•[MF.”„ã’P‰¿, 
--		S_”„ã“`•[MF.”„ã‹àŠz,
		S_”„ã“`•[HF.“`•[‹æ•ª

	FROM 
		S_”„ã“`•[HF INNER JOIN S_”„ã“`•[MF ON
		(S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD) AND
		(S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô†)

	WHERE (S_”„ã“`•[HF.Šé‹ÆCD=@agintKigyoCd) AND
		 (S_”„ã“`•[HF.“X•ÜCD=@agintTenpoCd) AND 
		 (S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†=@agintDenpyoNo) AND 
		 (S_”„ã“`•[HF.Žd“üæCD=@agintSiiresakiCd)) 

	AS ”„ã“`•[F 

	LEFT JOIN (SELECT 
		S_Žd“ü“`•[HF.Šé‹ÆCD, 
		S_Žd“ü“`•[HF.“X•ÜCD, 
		S_Žd“ü“`•[HF.Šé‹Æ“`•[”Ô†, 
		S_Žd“ü“`•[MF.s”Ô†, 
		S_Žd“ü“`•[MF.Šé‹ÆHÞCD, 
		S_Žd“ü“`•[HF.Žd“üæCD, 
		S_Žd“ü“`•[MF.Žd“ü”—Ê, 
		CASE WHEN @agintTenpoKbn = 3 THEN S_Žd“ü“`•[MF.Žd“ü’P‰¿ ELSE S_Žd“ü“`•[MF.“X•ÜŽd“ü’P‰¿ END AS Žd“ü’P‰¿,
		CASE WHEN @agintTenpoKbn = 3 THEN S_Žd“ü“`•[MF.Žd“ü‹àŠz ELSE S_Žd“ü“`•[MF.“X•ÜŽd“ü‹àŠz END AS Žd“ü‹àŠz,
--		S_Žd“ü“`•[MF.Žd“ü’P‰¿, 
--		S_Žd“ü“`•[MF.Žd“ü‹àŠz,
		S_Žd“ü“`•[HF.“`•[‹æ•ª

	FROM S_Žd“ü“`•[HF INNER JOIN S_Žd“ü“`•[MF ON 
		(S_Žd“ü“`•[HF.Šé‹ÆCD = S_Žd“ü“`•[MF.Šé‹ÆCD) AND 
		(S_Žd“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_Žd“ü“`•[MF.Šé‹Æ“`•[”Ô†)
	
	WHERE ((S_Žd“ü“`•[HF.Šé‹ÆCD=@agintKigyoCd) AND 
		(S_Žd“ü“`•[HF.“X•ÜCD=@agintTenpoCd) AND 
		(S_Žd“ü“`•[HF.Šé‹Æ“`•[”Ô†=@agintDenpyoNo) AND 
		(S_Žd“ü“`•[HF.Žd“üæCD=@agintSiiresakiCd))) 

	AS Žd“ü“`•[F ON 

	(”„ã“`•[F.Žd“üæCD = Žd“ü“`•[F.Žd“üæCD) AND 
	(”„ã“`•[F.Šé‹ÆHÞCD = Žd“ü“`•[F.Šé‹ÆHÞCD) AND 
	(”„ã“`•[F.s”Ô† = Žd“ü“`•[F.s”Ô†) AND 
	(”„ã“`•[F.Šé‹Æ“`•[”Ô† = Žd“ü“`•[F.Šé‹Æ“`•[”Ô†) AND 
	(”„ã“`•[F.“X•ÜCD = Žd“ü“`•[F.“X•ÜCD) AND 
	(”„ã“`•[F.Šé‹ÆCD = Žd“ü“`•[F.Šé‹ÆCD)) 

	LEFT JOIN VM_Šé‹Æ“X•ÜHÞ ON 
		(”„ã“`•[F.Šé‹ÆHÞCD = VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞCD) AND 
		(”„ã“`•[F.“X•ÜCD = VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD) AND 
		(”„ã“`•[F.Šé‹ÆCD = VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD)

	LEFT JOIN M_’PˆÊ ON 
				(CASE
					WHEN (VM_Šé‹Æ“X•ÜHÞ.Žd“üæCD=@agintSiiresakiCd) AND 
					 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
						(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
						VM_Šé‹Æ“X•ÜHÞ.’P‰¿’PˆÊ
					WHEN VM_Šé‹Æ“X•ÜHÞ.VŽd“üæCD=@agintSiiresakiCd  AND 
					 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
						(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
						VM_Šé‹Æ“X•ÜHÞ.V’P‰¿’PˆÊ 
					ELSE NULL
				END) = M_’PˆÊ.’PˆÊCD

UNION

SELECT 
		Žd“ü“`•[F.Šé‹ÆHÞCD, 
		VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞ–¼Ì, 
		CASE
			WHEN (VM_Šé‹Æ“X•ÜHÞ.Žd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.‹KŠi
			WHEN (VM_Šé‹Æ“X•ÜHÞ.VŽd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.V‹KŠi
			ELSE NULL
			END,
		CASE
			WHEN (VM_Šé‹Æ“X•ÜHÞ.Žd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.”­’“ü”
			WHEN (VM_Šé‹Æ“X•ÜHÞ.VŽd“üæCD=@agintSiiresakiCd) AND 
			 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
				(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
				VM_Šé‹Æ“X•ÜHÞ.V”­’“ü”
			ELSE NULL
		END,
		”„ã“`•[F.”„ã”—Ê, 
		Žd“ü“`•[F.Žd“ü”—Ê, 
		M_’PˆÊ.’PˆÊ–¼Ì, 
		”„ã“`•[F.”„ã’P‰¿, 
		Žd“ü“`•[F.Žd“ü’P‰¿, 
		”„ã“`•[F.”„ã‹àŠz,
		Žd“ü“`•[F.Žd“ü‹àŠz,
		Žd“ü“`•[F.s”Ô†,
		Žd“ü“`•[F.Šé‹Æ“`•[”Ô†,
		Žd“ü“`•[F.“`•[‹æ•ª


FROM ((SELECT 
		S_Žd“ü“`•[HF.Šé‹ÆCD, 
		S_Žd“ü“`•[HF.“X•ÜCD, 
		S_Žd“ü“`•[HF.Šé‹Æ“`•[”Ô†, 
		S_Žd“ü“`•[MF.s”Ô†, 
		S_Žd“ü“`•[MF.Šé‹ÆHÞCD, 
		S_Žd“ü“`•[HF.Žd“üæCD, 
		S_Žd“ü“`•[MF.Žd“ü”—Ê, 
		CASE WHEN @agintTenpoKbn = 3 THEN S_Žd“ü“`•[MF.Žd“ü’P‰¿ ELSE S_Žd“ü“`•[MF.“X•ÜŽd“ü’P‰¿ END AS Žd“ü’P‰¿,
		CASE WHEN @agintTenpoKbn = 3 THEN S_Žd“ü“`•[MF.Žd“ü‹àŠz ELSE S_Žd“ü“`•[MF.“X•ÜŽd“ü‹àŠz END AS Žd“ü‹àŠz,
--		S_Žd“ü“`•[MF.Žd“ü’P‰¿, 
--		S_Žd“ü“`•[MF.Žd“ü‹àŠz,
		S_Žd“ü“`•[HF.“`•[‹æ•ª

	FROM 
		S_Žd“ü“`•[HF INNER JOIN S_Žd“ü“`•[MF ON
		(S_Žd“ü“`•[HF.Šé‹ÆCD = S_Žd“ü“`•[MF.Šé‹ÆCD) AND
		(S_Žd“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_Žd“ü“`•[MF.Šé‹Æ“`•[”Ô†)

	WHERE (S_Žd“ü“`•[HF.Šé‹ÆCD=@agintKigyoCd) AND
		 (S_Žd“ü“`•[HF.“X•ÜCD=@agintTenpoCd) AND 
		 (S_Žd“ü“`•[HF.Šé‹Æ“`•[”Ô†=@agintDenpyoNo) AND 
		 (S_Žd“ü“`•[HF.Žd“üæCD=@agintSiiresakiCd)) 

	AS Žd“ü“`•[F 

	LEFT JOIN (SELECT 
		S_”„ã“`•[HF.Šé‹ÆCD, 
		S_”„ã“`•[HF.“X•ÜCD, 
		S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†, 
		S_”„ã“`•[MF.s”Ô†, 
		S_”„ã“`•[MF.Šé‹ÆHÞCD, 
		S_”„ã“`•[HF.Žd“üæCD, 
		S_”„ã“`•[MF.”„ã”—Ê, 
		CASE WHEN @agintTenpoKbn = 3 THEN S_”„ã“`•[MF.”„ã’P‰¿ ELSE S_”„ã“`•[MF.“X•Ü”„ã’P‰¿ END AS ”„ã’P‰¿,
		CASE WHEN @agintTenpoKbn = 3 THEN S_”„ã“`•[MF.”„ã‹àŠz ELSE S_”„ã“`•[MF.“X•Ü”„ã‹àŠz END AS ”„ã‹àŠz,
--		S_”„ã“`•[MF.”„ã’P‰¿, 
--		S_”„ã“`•[MF.”„ã‹àŠz,
		S_”„ã“`•[HF.“`•[‹æ•ª

	FROM S_”„ã“`•[HF INNER JOIN S_”„ã“`•[MF ON 
		(S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD) AND 
		(S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô†)
	
	WHERE ((S_”„ã“`•[HF.Šé‹ÆCD=@agintKigyoCd) AND 
		(S_”„ã“`•[HF.“X•ÜCD=@agintTenpoCd) AND 
		(S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†=@agintDenpyoNo) AND 
		(S_”„ã“`•[HF.Žd“üæCD=@agintSiiresakiCd))) 

	AS ”„ã“`•[F ON 

	(Žd“ü“`•[F.Žd“üæCD = ”„ã“`•[F.Žd“üæCD) AND 
	(Žd“ü“`•[F.Šé‹ÆHÞCD = ”„ã“`•[F.Šé‹ÆHÞCD) AND 
	(Žd“ü“`•[F.s”Ô† = ”„ã“`•[F.s”Ô†) AND 
	(Žd“ü“`•[F.Šé‹Æ“`•[”Ô† = ”„ã“`•[F.Šé‹Æ“`•[”Ô†) AND 
	(Žd“ü“`•[F.Šé‹ÆCD = ”„ã“`•[F.Šé‹ÆCD)) 

	LEFT JOIN VM_Šé‹Æ“X•ÜHÞ ON 
		(Žd“ü“`•[F.Šé‹ÆHÞCD = VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆHÞCD) AND 
		(Žd“ü“`•[F.“X•ÜCD = VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD) AND 
		(Žd“ü“`•[F.Šé‹ÆCD = VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD)

	LEFT JOIN M_’PˆÊ ON  
				(CASE
					WHEN (VM_Šé‹Æ“X•ÜHÞ.Žd“üæCD=@agintSiiresakiCd) AND 
					 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
						(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
						VM_Šé‹Æ“X•ÜHÞ.’P‰¿’PˆÊ
					WHEN VM_Šé‹Æ“X•ÜHÞ.VŽd“üæCD=@agintSiiresakiCd  AND 
					 	(VM_Šé‹Æ“X•ÜHÞ.Šé‹ÆCD=@agintKigyoCd) AND
						(VM_Šé‹Æ“X•ÜHÞ.“X•ÜCD=@agintTenpoCd) THEN
						VM_Šé‹Æ“X•ÜHÞ.V’P‰¿’PˆÊ 
					ELSE NULL
				END) = M_’PˆÊ.’PˆÊCD

ORDER BY 			 ”„ã“`•[F.s”Ô†






GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

