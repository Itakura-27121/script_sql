
--*************************************************************
--****** 僆僽僕僃僋僩 : 價儏乕 [toho].[VK_攦妡惂屼擔]
--****** 峏怴棜楌 丂丂: 2004/02/17 怴婯嶌惉 Yamamura.
--****** 峏怴棜楌 丂丂: 2010/10/13 攦妡壖掲傔懳墳 Yamamura.
--*************************************************************
if exists (select * from sysobjects where id = object_id('VK_攦妡惂屼擔') and sysstat & 0xf = 2)
	drop view VK_攦妡惂屼擔
GO

CREATE VIEW VK_攦妡惂屼擔 

AS

SELECT 
	M_婇嬈巇擖愭.婇嬈CD,
	M_婇嬈巇擖愭.巇擖愭CD,
	CASE WHEN IsNull(M_攦妡狠嫩百.嬫暘,WM_婇嬈攦妡愝掕.嬫暘)=1 THEN
		CASE WHEN IsNull(WK_攦妡掲.掲擔,'')<REPLACE(CONVERT(varchar,dateadd(d,-1*IsNull(M_攦妡狠嫩百.擔悢,WM_婇嬈攦妡愝掕.擔悢),GETDATE()),111),'-','/')
		THEN REPLACE(CONVERT(varchar,dateadd(d,-1*IsNull(M_攦妡狠嫩百.擔悢,WM_婇嬈攦妡愝掕.擔悢),GETDATE()),111),'-','/')
		ELSE WK_攦妡掲.掲擔 END
	WHEN IsNull(M_攦妡狠嫩百.嬫暘,WM_婇嬈攦妡愝掕.嬫暘)=2 THEN
		CASE WHEN IsNull(WK_攦妡掲.掲擔,'')<IsNull(M_攦妡狠嫩百.擔晅,WM_婇嬈攦妡愝掕.擔晅)
		THEN IsNull(M_攦妡狠嫩百.擔晅,WM_婇嬈攦妡愝掕.擔晅)
		ELSE IsNull(WK_攦妡掲.掲擔,'') END
	ELSE WK_攦妡掲.掲擔 END AS 攦妡掲擭寧擔
--IsNull(M_攦妡狠嫩百.擔悢,WM_婇嬈攦妡愝掕.擔悢),
--IsNull(M_攦妡狠嫩百.擔晅,WM_婇嬈攦妡愝掕.擔晅),
--WK_攦妡掲.掲擔 
FROM M_婇嬈巇擖愭 

LEFT JOIN M_攦妡狠嫩百 
	ON M_婇嬈巇擖愭.婇嬈CD=M_攦妡狠嫩百.婇嬈CD 
	AND M_婇嬈巇擖愭.巇擖愭CD=M_攦妡狠嫩百.巇擖愭CD 

LEFT JOIN M_婇嬈 
	ON M_婇嬈巇擖愭.婇嬈CD=M_婇嬈.婇嬈CD 

LEFT JOIN (SELECT * FROM M_攦妡狠嫩百 WHERE 巇擖愭CD=0) WM_婇嬈攦妡愝掕 
	ON M_婇嬈巇擖愭.婇嬈CD=WM_婇嬈攦妡愝掕.婇嬈CD 

LEFT JOIN (SELECT 婇嬈CD,巇擖愭CD,MAX(攦妡掲擭寧擔) AS 掲擔 FROM 
			(SELECT 婇嬈CD,巇擖愭CD,攦妡掲擭寧擔 FROM S_攦妡掲F 
		     UNION
		   	 SELECT 婇嬈CD,巇擖愭CD,攦妡掲擭寧擔 FROM S_攦妡壖掲F 
		    ) TMP_攦妡掲 
		   GROUP BY 婇嬈CD,巇擖愭CD) WK_攦妡掲
ON M_婇嬈巇擖愭.婇嬈CD=WK_攦妡掲.婇嬈CD 
AND M_婇嬈巇擖愭.巇擖愭CD=WK_攦妡掲.巇擖愭CD 
