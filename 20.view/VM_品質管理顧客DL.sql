--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : View [VM_•i¿ŠÇ—ŒÚ‹qDL]
--****** XV—š—ğ @@: 2009/01/27 V‹Kì¬ By ‘å’ë
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_•i¿ŠÇ—ŒÚ‹qDL') and sysstat & 0xf = 2)
	drop view VM_•i¿ŠÇ—ŒÚ‹qDL
GO

CREATE VIEW VM_•i¿ŠÇ—ŒÚ‹qDL

AS

select
	 M_ŒÚ‹q.ŒÚ‹qCD as ‚¨‹q—l”Ô†
	,M_ŒÚ‹q.‰ïĞ–¼
	,M_ŒÚ‹q.‰ïĞ–¼¶Å
	,M_ŒÚ‹q.—X•Ö”Ô†
	,M_ŒÚ‹q.“s“¹•{Œ§ + M_ŒÚ‹q.ZŠ1 + M_ŒÚ‹q.ZŠ2 as Šİ’n
	,M_ŒÚ‹q.Ò°Ù±ÄŞÚ½
	,M_ŒÚ‹q.TEL
	,M_ŒÚ‹q.FAX
	,M_ŒÚ‹q.’S“–Ò–¼
	,M_ŒÚ‹q.Š‘®
	,M_ŒÚ‹q.–ğE
	,case when M_ŒÚ‹q.¿‹æÌ×¸Ş=1 then '“¯ã' else M_ŒÚ‹q.¿‹æ end as ¿‹æ
 	,55 as Šé‹ÆCD
	,1 as “X•ÜCD 	

from M_•i¿ŠÇ—ŒÚ‹q M_ŒÚ‹q

GO