
--*************************************************************
--****** ƒIƒuƒWƒFƒNƒg : ƒrƒ…[ [VS_‰ïŒv˜AŒg”„ã“ú•ñ–¾×ƒf[ƒ^]
--****** XV—š—ð     : Rev 22.11.16 No.306 ”„ã“ú•ñ“ü—Í‚Ì‹@”\’Ç‰Áis-1140j by tamura
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_‰ïŒv˜AŒg”„ã“ú•ñ–¾×ƒf[ƒ^') and sysstat & 0xf = 2)
    drop view VS_‰ïŒv˜AŒg”„ã“ú•ñ–¾×ƒf[ƒ^
GO

CREATE VIEW [dbo].[VS_‰ïŒv˜AŒg”„ã“ú•ñ–¾×ƒf[ƒ^]

AS

SELECT 
A_‰c‹Æ“ú•ñ“à–ó–¾×.Šé‹ÆCD
,M_Šé‹Æ.Šé‹Æ–¼Ì
,A_‰c‹Æ“ú•ñ“à–ó–¾×.“X•ÜCD
,M_“X•ÜÚ×.Ž©ŽÐŠÇ—“X•ÜCD
,M_“X•Ü.“X•Ü–¼Ì
,A_‰c‹Æ“ú•ñ“à–ó–¾×.”„ã“ú
,A_‰c‹Æ“ú•ñ“à–ó–¾×.ƒJƒeƒSƒŠCD AS ƒJƒeƒSƒŠƒR[ƒh
,A_‰c‹Æ“ú•ñ“à–ó–¾×.ƒJƒeƒSƒŠ–¼Ì
,ISNULL(F_¬ŒûŒ»‹ào‹àF.w“üæ–¼,'') AS w“üæ
,CASE WHEN A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª = 1 THEN ISNULL(F_¬ŒûŒ»‹ào‹àF.‰È–ÚCD,0) ELSE ISNULL(A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×CD,0) END AS –¾×ƒR[ƒh
,CASE WHEN A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª = 1 THEN ISNULL(M_¬ŒûŒ»‹à‰È–Ú.‰È–Ú–¼Ì,'') ELSE ISNULL(A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×–¼Ì,'') END AS –¾×–¼Ì 
,CASE WHEN A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª = 1 THEN ISNULL(F_¬ŒûŒ»‹ào‹àF.”—Ê,0) ELSE ISNULL(A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Œ”,0) END AS Œ”
,CASE WHEN A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª = 1 THEN ISNULL(F_¬ŒûŒ»‹ào‹àF.‹àŠz,0) ELSE ISNULL(A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×‹àŠz,0) END AS ‹àŠz
,CASE WHEN A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª = 1 THEN ISNULL(F_¬ŒûŒ»‹ào‹àF.•i–Ú,'') ELSE ISNULL(A_‰c‹Æ“ú•ñ“à–ó–¾×.”õl,'') END AS ”õl
,A_‰c‹Æ“ú•ñ“à–ó–¾×.“o˜^“ú•t AS “o˜^“úŽž
,A_‰c‹Æ“ú•ñ“à–ó–¾×.XV“ú•t AS ÅIXV“úŽž
FROM A_‰c‹Æ“ú•ñ“à–ó–¾× WITH(NOLOCK)
LEFT JOIN M_Šé‹Æ WITH(NOLOCK)
ON A_‰c‹Æ“ú•ñ“à–ó–¾×.Šé‹ÆCD=M_Šé‹Æ.Šé‹ÆCD
LEFT JOIN M_“X•Ü WITH(NOLOCK)
ON A_‰c‹Æ“ú•ñ“à–ó–¾×.Šé‹ÆCD=M_“X•Ü.Šé‹ÆCD
AND A_‰c‹Æ“ú•ñ“à–ó–¾×.“X•ÜCD=M_“X•Ü.“X•ÜCD
LEFT JOIN M_“X•ÜÚ× WITH(NOLOCK)
ON A_‰c‹Æ“ú•ñ“à–ó–¾×.Šé‹ÆCD=M_“X•ÜÚ×.Šé‹ÆCD
AND A_‰c‹Æ“ú•ñ“à–ó–¾×.“X•ÜCD=M_“X•ÜÚ×.“X•ÜCD
LEFT JOIN F_¬ŒûŒ»‹ào‹àF WITH(NOLOCK)
ON A_‰c‹Æ“ú•ñ“à–ó–¾×.Šé‹ÆCD=F_¬ŒûŒ»‹ào‹àF.Šé‹ÆCD
AND A_‰c‹Æ“ú•ñ“à–ó–¾×.“X•ÜCD=F_¬ŒûŒ»‹ào‹àF.“X•ÜCD
AND A_‰c‹Æ“ú•ñ“à–ó–¾×.”„ã“ú=F_¬ŒûŒ»‹ào‹àF.”NŒŽ“ú
AND A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª=1
LEFT JOIN M_¬ŒûŒ»‹à‰È–Ú WITH(NOLOCK)
ON F_¬ŒûŒ»‹ào‹àF.Šé‹ÆCD=M_¬ŒûŒ»‹à‰È–Ú.Šé‹ÆCD
AND F_¬ŒûŒ»‹ào‹àF.‰È–ÚCD=M_¬ŒûŒ»‹à‰È–Ú.‰È–ÚCD

WHERE (CASE WHEN A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª = 1 THEN ISNULL(F_¬ŒûŒ»‹ào‹àF.”—Ê,0) ELSE ISNULL(A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Œ”,0) END > 0 
  OR CASE WHEN A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×Ží‹æ•ª = 1 THEN ISNULL(F_¬ŒûŒ»‹ào‹àF.‹àŠz,0) ELSE ISNULL(A_‰c‹Æ“ú•ñ“à–ó–¾×.–¾×‹àŠz,0) END > 0)


GO
