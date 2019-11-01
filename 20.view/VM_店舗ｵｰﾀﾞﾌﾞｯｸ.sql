--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [toho].[VM_“X•Üµ°ÀÞÌÞ¯¸]
--****** XV—š—ð @@: Revision 1.0.0 2002/01/10 V‹Kì¬ Tashiro.
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_“X•Üµ°ÀÞÌÞ¯¸]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_“X•Üµ°ÀÞÌÞ¯¸]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW VM_“X•Üµ°ÀÞÌÞ¯¸

AS


SELECT M_“X•Ü.Šé‹ÆCD,M_“X•Ü.“X•ÜCD,M_“X•Ü.‹Æ‘ÔCD
     ,M_µ°ÀÞÌÞ¯¸.”­’•ª—ÞCD,M_”­’•ª—Þ.”­’•ª—Þ–¼Ì
     ,M_µ°ÀÞÌÞ¯¸.HÞCD,M_µ°ÀÞÌÞ¯¸.—Dæ‡ˆÊ
     ,0 as “o˜^‹æ•ª
     FROM (M_µ°ÀÞÌÞ¯¸ INNER JOIN M_“X•Ü
     ON (M_µ°ÀÞÌÞ¯¸.Šé‹ÆCD=M_“X•Ü.Šé‹ÆCD) AND (M_µ°ÀÞÌÞ¯¸.“X•ÜCD=M_“X•Ü.“X•ÜCD))
     INNER JOIN M_”­’•ª—Þ
     ON (M_µ°ÀÞÌÞ¯¸.Šé‹ÆCD = M_”­’•ª—Þ.Šé‹ÆCD) AND (M_µ°ÀÞÌÞ¯¸.“X•ÜCD = M_”­’•ª—Þ.“X•ÜCD)
     AND (M_µ°ÀÞÌÞ¯¸.”­’•ª—ÞCD = M_”­’•ª—Þ.”­’•ª—ÞCD)
   

    UNION ALL

    SELECT M_“X•Ü.Šé‹ÆCD,M_“X•Ü.“X•ÜCD,M_“X•Ü.‹Æ‘ÔCD
     ,M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.”­’•ª—ÞCD,('(‹Æ‘Ô)' + M_‹Æ‘Ô”­’•ª—Þ.”­’•ª—Þ–¼Ì)as ”­’•ª—Þ–¼Ì
     ,M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.HÞCD,M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.—Dæ‡ˆÊ
     ,1 as “o˜^‹æ•ª
     FROM M_‹Æ‘Ôµ°ÀÞÌÞ¯¸ INNER JOIN M_“X•Ü
     ON (M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.Šé‹ÆCD=M_“X•Ü.Šé‹ÆCD) AND (M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.‹Æ‘ÔCD=M_“X•Ü.‹Æ‘ÔCD)
     INNER JOIN M_‹Æ‘Ô”­’•ª—Þ
     ON (M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.Šé‹ÆCD = M_‹Æ‘Ô”­’•ª—Þ.Šé‹ÆCD)
     AND (M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.‹Æ‘ÔCD = M_‹Æ‘Ô”­’•ª—Þ.‹Æ‘ÔCD)
     AND (M_‹Æ‘Ôµ°ÀÞÌÞ¯¸.”­’•ª—ÞCD = M_‹Æ‘Ô”­’•ª—Þ.”­’•ª—ÞCD)
