--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [toho].[PE_‹Î‘ÓŽÀÑ‘ÎÛ“ú•tŽæ“¾]
--****** XV—š—ð @@: Revision 1.0.0 2002/03/07 V‹Kì¬ Yamamura.
--****** XV—š—ð @@: Revision 12.10.18 M_¼ÌÄŠî–{ËVM_“X•Ü•Ê‹Î‘ÓÝ’è‚ðŒ©‚é‚æ‚¤‚ÉC³ by _“c.
--*************************************************************
SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PE_‹Î‘ÓŽÀÑ‘ÎÛ“ú•tŽæ“¾
GO

CREATE PROCEDURE PE_‹Î‘ÓŽÀÑ‘ÎÛ“ú•tŽæ“¾
			@apstrFromDate			varchar(10),
			@apstrToDate			varchar(10)
AS

	SELECT          
			A_“ú•Ê”„ãF.Šé‹ÆCD, 
			A_“ú•Ê”„ãF.“X•ÜCD,
			M_•”.•”CD, 
	        A_“ú•Ê”„ãF.—j“ú‹æ•ª,
			A_“ú•Ê”„ãF.ƒ”„ã,
			A_“ú•Ê”„ãF.”„ã“ú
	FROM    
			A_“ú•Ê”„ãF 
--		INNER JOIN M_¼ÌÄŠî–{ ON A_“ú•Ê”„ãF.Šé‹ÆCD = M_¼ÌÄŠî–{.Šé‹ÆCD 
		INNER JOIN VM_“X•Ü•Ê‹Î‘ÓÝ’è ON A_“ú•Ê”„ãF.Šé‹ÆCD = VM_“X•Ü•Ê‹Î‘ÓÝ’è.Šé‹ÆCD 
		AND A_“ú•Ê”„ãF.“X•ÜCD = VM_“X•Ü•Ê‹Î‘ÓÝ’è.“X•ÜCD
		INNER JOIN M_•” ON A_“ú•Ê”„ãF.Šé‹ÆCD = M_•”.Šé‹ÆCD
		INNER JOIN
			(SELECT Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª, 
					(CASE WHEN COUNT(Šé‹ÆCD)=0 THEN 1 ELSE CASE WHEN COUNT(Šé‹ÆCD)>=3 THEN 2 ELSE COUNT(Šé‹ÆCD) END END) AS Œ”
	                 FROM	A_“ú•Ê”„ãF 
					 WHERE  ”„ã“ú BETWEEN @apstrFromDate AND @apstrToDate
	                 GROUP BY     Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª) WK_“ú”
		ON 	WK_“ú”.Šé‹ÆCD = A_“ú•Ê”„ãF.Šé‹ÆCD
		AND	WK_“ú”.“X•ÜCD = A_“ú•Ê”„ãF.“X•ÜCD
		AND WK_“ú”.—j“ú‹æ•ª = A_“ú•Ê”„ãF.—j“ú‹æ•ª
	WHERE 
		A_“ú•Ê”„ãF.”„ã“ú BETWEEN @apstrFromDate AND @apstrToDate
		AND NOT CONVERT(varchar,A_“ú•Ê”„ãF.Šé‹ÆCD)+A_“ú•Ê”„ãF.”„ã“ú+CONVERT(varchar,A_“ú•Ê”„ãF.“X•ÜCD) IN
	    	(SELECT	CONVERT(varchar,A_“ú•Ê”„ãF.Šé‹ÆCD)+MIN(”„ã“ú)+CONVERT(varchar,A_“ú•Ê”„ãF.“X•ÜCD) AS ”„ã“ú
	         FROM	A_“ú•Ê”„ãF INNER JOIN
	    		    (SELECT Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª, MAX(ƒ”„ã) AS ƒ”„ã, COUNT(Šé‹ÆCD) AS Œ”
	                 FROM	A_“ú•Ê”„ãF 
					 WHERE  ”„ã“ú BETWEEN @apstrFromDate AND @apstrToDate
	                 GROUP BY     Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª) MAX_”„ã 
				ON 	A_“ú•Ê”„ãF.Šé‹ÆCD = MAX_”„ã.Šé‹ÆCD 
				AND	A_“ú•Ê”„ãF.“X•ÜCD = MAX_”„ã.“X•ÜCD 
				AND A_“ú•Ê”„ãF.—j“ú‹æ•ª = MAX_”„ã.—j“ú‹æ•ª 
				AND A_“ú•Ê”„ãF.ƒ”„ã = MAX_”„ã.ƒ”„ã 
				AND Œ” > 3
	      	 WHERE A_“ú•Ê”„ãF.”„ã“ú BETWEEN @apstrFromDate AND @apstrToDate
	         GROUP BY	A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD, MAX_”„ã.“X•ÜCD,A_“ú•Ê”„ãF.—j“ú‹æ•ª
			 UNION
	    	 SELECT	CONVERT(varchar,A_“ú•Ê”„ãF.Šé‹ÆCD)+MIN(”„ã“ú)+CONVERT(varchar,A_“ú•Ê”„ãF.“X•ÜCD) AS ”„ã“ú
	         FROM	A_“ú•Ê”„ãF INNER JOIN
	    		    (SELECT Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª, MIN(ƒ”„ã) AS ƒ”„ã, COUNT(Šé‹ÆCD) AS Œ”
	                 FROM	A_“ú•Ê”„ãF 
					 WHERE  ”„ã“ú BETWEEN @apstrFromDate AND @apstrToDate
	                 GROUP BY     Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª) MIN_”„ã 
				ON 	A_“ú•Ê”„ãF.Šé‹ÆCD = MIN_”„ã.Šé‹ÆCD 
				AND	A_“ú•Ê”„ãF.“X•ÜCD = MIN_”„ã.“X•ÜCD 
				AND A_“ú•Ê”„ãF.—j“ú‹æ•ª = MIN_”„ã.—j“ú‹æ•ª 
				AND A_“ú•Ê”„ãF.ƒ”„ã = MIN_”„ã.ƒ”„ã 
				AND Œ” > 2
	      	 WHERE A_“ú•Ê”„ãF.”„ã“ú BETWEEN @apstrFromDate AND @apstrToDate
	         GROUP BY	A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD, MIN_”„ã.“X•ÜCD,A_“ú•Ê”„ãF.—j“ú‹æ•ª)
	ORDER BY 
		A_“ú•Ê”„ãF.Šé‹ÆCD, A_“ú•Ê”„ãF.“X•ÜCD, M_•”.•”CD, A_“ú•Ê”„ãF.—j“ú‹æ•ª, A_“ú•Ê”„ãF.”„ã“ú DESC
	         
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

