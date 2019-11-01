--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : View [VA_’nˆæ•Ê¤•i”„ã]
--****** XV—š—ð @@: 2008/01/16 V‹Kì¬ By ‘å’ë
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_’nˆæ•Ê¤•i”„ã') and sysstat & 0xf = 2)
	drop view VA_’nˆæ•Ê¤•i”„ã
GO

CREATE VIEW VA_’nˆæ•Ê¤•i”„ã

AS

select
	A_‘î”z”„ã“`•[HF.Šé‹ÆCD,
	M_Šé‹Æ.Šé‹Æ–¼Ì,
	M_‹Æ‘Ô.‹Æ‘ÔCD,
	M_‹Æ‘Ô.‹Æ‘Ô–¼Ì,
	M_’n‹æ.’n‹æCD,
	M_’n‹æ.’n‹æ–¼Ì,
	A_‘î”z”„ã“`•[HF.“X•ÜCD,
	M_“X•Ü.“X•Ü–¼Ì,
	A_‘î”z”„ã“`•[HF.”„ã“ú,
	A_‘î”z”„ã“`•[MF.¤•iCD,
	A_‘î”z”„ã“`•[MF.¤•i–¼Ì,
    isnull(sum(case when Ä¯ËßÝ¸ÞÌ×¸Þ=-1 
    			then -A_‘î”z”„ã“`•[MF.”„‰¿‹àŠz 
    			else  A_‘î”z”„ã“`•[MF.”„‰¿‹àŠz 
    end),0) as ”„ã‹àŠz,
    isnull(sum(case when Ä¯ËßÝ¸ÞÌ×¸Þ=-1 
    			then -A_‘î”z”„ã“`•[MF.”—Ê 
    			else  A_‘î”z”„ã“`•[MF.”—Ê 
    end),0) as ”„ã”—Ê,
	M_“X•ÜZŠ.´Ø±CD,
	M_´Ø±.´Ø±–¼Ì,
	M_“X•ÜZŠ.’nˆæCD,
	M_“X•ÜZŠ.’nˆæ–¼Ì,
	M_“X•ÜZŠ.—X•Ö”Ô†,
	M_“X•ÜZŠ.“s“¹•{Œ§–¼ as “s“¹•{Œ§,
	M_“X•ÜZŠ.Žs‹æ’¬‘º–¼ as Žs‹æ’¬‘º,
	M_“X•ÜZŠ.’¬ˆæ–¼ as ’¬ˆæ 

from A_‘î”z”„ã“`•[HF

inner join M_Šé‹Æ 
	on  A_‘î”z”„ã“`•[HF.Šé‹ÆCD = M_Šé‹Æ.Šé‹ÆCD 
inner join M_“X•Ü 
	on  A_‘î”z”„ã“`•[HF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD 
	and A_‘î”z”„ã“`•[HF.“X•ÜCD = M_“X•Ü.“X•ÜCD
inner join M_‹Æ‘Ô 
	on  M_“X•Ü.Šé‹ÆCD = M_‹Æ‘Ô.Šé‹ÆCD
	and M_“X•Ü.‹Æ‘ÔCD = M_‹Æ‘Ô.‹Æ‘ÔCD
inner join  M_’n‹æ
	on  M_“X•Ü.Šé‹ÆCD = M_’n‹æ.Šé‹ÆCD
	and M_“X•Ü.’n‹æCD = M_’n‹æ.’n‹æCD
left join M_“X•ÜZŠ
	on  A_‘î”z”„ã“`•[HF.Šé‹ÆCD = M_“X•ÜZŠ.Šé‹ÆCD 
	and A_‘î”z”„ã“`•[HF.“X•ÜCD = M_“X•ÜZŠ.“X•ÜCD
	and A_‘î”z”„ã“`•[HF.’nˆæCD = M_“X•ÜZŠ.’nˆæCD
left join M_´Ø±
	on  A_‘î”z”„ã“`•[HF.Šé‹ÆCD = M_´Ø±.Šé‹ÆCD 
	and A_‘î”z”„ã“`•[HF.“X•ÜCD = M_´Ø±.“X•ÜCD
	and M_“X•ÜZŠ.´Ø±CD = M_´Ø±.´Ø±CD
left join A_‘î”z”„ã“`•[MF
	on  A_‘î”z”„ã“`•[HF.Šé‹ÆCD = A_‘î”z”„ã“`•[MF.Šé‹ÆCD 
	and A_‘î”z”„ã“`•[HF.“X•ÜCD = A_‘î”z”„ã“`•[MF.“X•ÜCD
	and A_‘î”z”„ã“`•[HF.”„ã“`•[”Ô† = A_‘î”z”„ã“`•[MF.”„ã“`•[”Ô†
	
where A_‘î”z”„ã“`•[HF.ŽæÁÌ×¸Þ=0
    and A_‘î”z”„ã“`•[HF.’nˆæCD<>0
 
group by
	A_‘î”z”„ã“`•[HF.Šé‹ÆCD,
	M_Šé‹Æ.Šé‹Æ–¼Ì,
	M_‹Æ‘Ô.‹Æ‘ÔCD,
	M_‹Æ‘Ô.‹Æ‘Ô–¼Ì,
	M_’n‹æ.’n‹æCD,
	M_’n‹æ.’n‹æ–¼Ì,
	A_‘î”z”„ã“`•[HF.“X•ÜCD,
	M_“X•Ü.“X•Ü–¼Ì,
	A_‘î”z”„ã“`•[HF.”„ã“ú,
	A_‘î”z”„ã“`•[MF.¤•iCD,
	A_‘î”z”„ã“`•[MF.¤•i–¼Ì,
	M_“X•ÜZŠ.´Ø±CD,
	M_´Ø±.´Ø±–¼Ì,
	M_“X•ÜZŠ.’nˆæCD,
	M_“X•ÜZŠ.’nˆæ–¼Ì,
	M_“X•ÜZŠ.—X•Ö”Ô†,
	M_“X•ÜZŠ.“s“¹•{Œ§–¼,
	M_“X•ÜZŠ.Žs‹æ’¬‘º–¼,
	M_“X•ÜZŠ.’¬ˆæ–¼ 

GO



 


 
	
