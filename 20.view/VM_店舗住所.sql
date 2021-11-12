--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : View [VM_“X•ÜZŠ]
--****** XV—š—ð @@: Rev 21.11.12  y•ÛŽç‘Î‰žzhelp-7228 ‘Î‰ž  by tamura
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_“X•ÜZŠ') and sysstat & 0xf = 2)
	drop view VM_“X•ÜZŠ
GO

CREATE VIEW [dbo].[VM_“X•ÜZŠ]

AS

SELECT M_“X•ÜZŠ.Šé‹ÆCD
      ,M_“X•ÜZŠ.“X•ÜCD
      ,M_“X•ÜZŠ.´Ø±CD
      ,M_´Ø±.´Ø±–¼Ì
      ,’nˆæCD
      ,—X•Ö”Ô†
      ,“s“¹•{Œ§–¼
      ,Žs‹æ’¬‘º–¼
      ,’¬ˆæ–¼
      ,’nˆæ–¼Ì
      ,’nˆæ¶Å–¼Ì
      ,¢‘Ñ”
      ,”z’B—\‘ªŽžŠÔ
      ,‹K’èÌ×¸Þ
      ,M_“X•ÜZŠ.XV“ú•t
  FROM M_“X•ÜZŠ WITH(NOLOCK)
  LEFT JOIN M_´Ø± WITH(NOLOCK)
  ON M_“X•ÜZŠ.Šé‹ÆCD=M_´Ø±.Šé‹ÆCD
  AND M_“X•ÜZŠ.“X•ÜCD=M_´Ø±.“X•ÜCD
  AND M_“X•ÜZŠ.´Ø±CD=M_´Ø±.´Ø±CD



GO



