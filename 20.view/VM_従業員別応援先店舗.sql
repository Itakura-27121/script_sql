if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [VM_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü]
--****** XV—š—ð     : Rev 12.4.12 V‹Kì¬ by _“c
--******              : Rev 15.5.21 ‰ž‰‡Œð’Ê”ïAŒð’Ê”ïŽx•¥Œ³ €–Ú’Ç‰Á by “c’†
--******              : Rev 15.6.16 Œð’Ê”ïŽx•¥Œ³Žæ“¾’l•ÏX by ¼–ì
--*************************************************************

CREATE VIEW VM_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü

AS

SELECT M_“X•Ü.Šé‹ÆCD
     , ISNULL(M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.‰ž‰‡æ“X•ÜCD, M_“X•Ü.“X•ÜCD) AS ‰ž‰‡æ“X•ÜCD
     , M_ŽÐˆõ.ŽÐˆõCD
     , M_ŽÐˆõ.“X•ÜCD
     , M_ŽÐˆõ.V“X•ÜCD
     , M_ŽÐˆõ.V“X•ÜŠJŽn“ú
     , M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.‰ž‰‡Œð’Ê”ï
     , ISNULL(M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.Œð’Ê”ïŽx•¥Œ³,M_‹Î‘ÓŠî–{.Œð’Ê”ïŽx•¥Œ³)Œð’Ê”ïŽx•¥Œ³
  FROM M_“X•Ü
  LEFT JOIN M_ŽÐˆõ
    ON M_“X•Ü.Šé‹ÆCD = M_ŽÐˆõ.Šé‹ÆCD
  LEFT JOIN M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü
    ON M_ŽÐˆõ.Šé‹ÆCD = M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.Šé‹ÆCD
   AND M_ŽÐˆõ.ŽÐˆõCD = M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.ŽÐˆõCD
  LEFT JOIN
     ( SELECT M_“X•Ü.Šé‹ÆCD
            , M_“X•Ü.FCµ°Å°Šé‹ÆCD
            , M_“X•Ü.“X•ÜCD
         FROM M_“X•Ü
        INNER JOIN M_Šé‹ÆC³
           ON M_“X•Ü.FCµ°Å°Šé‹ÆCD = M_Šé‹ÆC³.Šé‹ÆCD
          AND M_Šé‹ÆC³.FC“X•ÜÝ’è = 1
       )“X•ÜFC”»’è
    ON M_ŽÐˆõ.Šé‹ÆCD = “X•ÜFC”»’è.Šé‹ÆCD
   AND M_ŽÐˆõ.“X•ÜCD = “X•ÜFC”»’è.“X•ÜCD
  LEFT JOIN M_‹Î‘ÓŠî–{ 
	ON ISNULL(“X•ÜFC”»’è.FCµ°Å°Šé‹ÆCD, M_“X•Ü.Šé‹ÆCD) = M_‹Î‘ÓŠî–{.Šé‹ÆCD  
   
 GROUP BY M_“X•Ü.Šé‹ÆCD
        , ISNULL(M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.‰ž‰‡æ“X•ÜCD, M_“X•Ü.“X•ÜCD)
        , M_ŽÐˆõ.ŽÐˆõCD
        , M_ŽÐˆõ.“X•ÜCD
        , M_ŽÐˆõ.V“X•ÜCD
        , M_ŽÐˆõ.V“X•ÜŠJŽn“ú
        , M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.‰ž‰‡Œð’Ê”ï
        , ISNULL(M_]‹Æˆõ•Ê‰ž‰‡æ“X•Ü.Œð’Ê”ïŽx•¥Œ³,M_‹Î‘ÓŠî–{.Œð’Ê”ïŽx•¥Œ³)

 GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO