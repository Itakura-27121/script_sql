if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VJ_Žó’ÃÞ°ÀDL_‘S“`•[_¿ÌÒØfax—p]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VJ_Žó’ÃÞ°ÀDL_‘S“`•[_¿ÌÒØfax—p]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [VJ_Žó’ÃÞ°ÀDL_‘S“`•[_¿ÌÒØfax—p]
 *  ”õl        : 
 *  XV—š—ð    : Rev 18.5.29  No.18_029 yƒEƒIƒNƒj—l‘Î‰žŠÜ‚ÞzŽg—p“ú‘Î‰ž(s-856)EV‹Kì¬ by ‹g‘º
 ************************************************************************/


CREATE VIEW VJ_Žó’ÃÞ°ÀDL_‘S“`•[_¿ÌÒØfax—p

AS

SELECT
     ‚g‚e.[ì¬“úŽž]
    ,‚g‚e.[AspitID]
    ,‚g‚e.[ÊßÀ°ÝCD]
    ,‚g‚e.[Šé‹ÆCD]
    ,‚g‚e.[Šé‹Æ–¼Ì]
    ,‚g‚e.[“X•ÜCD]
    ,‚g‚e.[“X•Ü–¼Ì]
    ,‚g‚e.[•”–åCD]
    ,‚g‚e.[•”–å–¼Ì]
    ,‚g‚e.[Žd“üæCD]
    ,‚g‚e.[Žd“üæ–¼Ì]
    ,‚g‚e.[Žd“üæ‰c‹ÆŠCD]
    ,‚g‚e.[Žd“üæ‰c‹ÆŠ–¼Ì]
    ,‚g‚e.[‰È–ÚCD]
    ,‚g‚e.[‰È–Ú–¼Ì]
    ,‚g‚e.[Šé‹Æ“`•[”Ô†]
    ,‚g‚e.[Œ³Šé‹Æ“`•[”Ô†]
    ,‚g‚e.[“`•[‹æ•ª]
    ,‚g‚e.[Žx•¥‹æ•ª]
    ,‚g‚e.[”­’“ú]
    ,REPLACE(‚g‚e.[”­’“ú], '/', '') AS ”­’“ú_FAX—p
    ,CASE DATEPART(WEEKDAY, ‚g‚e.[”­’“ú])
     WHEN 1 THEN '“ú' 
     WHEN 2 THEN 'ŒŽ' 
     WHEN 3 THEN '‰Î' 
     WHEN 4 THEN '…' 
     WHEN 5 THEN '–Ø' 
     WHEN 6 THEN '‹à' 
     WHEN 7 THEN '“y' 
     END AS ”­’“ú_—j“ú
    ,‚g‚e.[Žd“ü“ú]
    ,‚g‚e.[¸ŽZŽd“ü“ú]
    ,REPLACE(‚g‚e.[¸ŽZŽd“ü“ú], '/', '') AS ¸ŽZŽd“ü“ú_FAX—p
    ,CASE DATEPART(WEEKDAY, ‚g‚e.[¸ŽZŽd“ü“ú])
     WHEN 1 THEN '“ú' 
     WHEN 2 THEN 'ŒŽ' 
     WHEN 3 THEN '‰Î' 
     WHEN 4 THEN '…' 
     WHEN 5 THEN '–Ø' 
     WHEN 6 THEN '‹à' 
     WHEN 7 THEN '“y' 
     END AS ¸ŽZŽd“ü“ú_—j“ú
    ,‚g‚e.[‘—MæFAX”Ô†]
    ,‚g‚e.[“X•ÜFAX”Ô†]
    ,‚l‚e.[s”Ô†]
    ,‚l‚e.[Šé‹ÆHÞCD]
    ,‚l‚e.[Šé‹ÆHÞ–¼Ì]
    ,‚l‚e.[‹KŠi]
    ,ISNULL(‚l‚e.[Šé‹ÆHÞ–¼Ì],'') + 'E' + ISNULL(‚l‚e.[‹KŠi],'') AS ¤•i–¼Ì_‹KŠi
    ,‚l‚e.[‹ÆŽÒHÞCD]
    ,‚l‚e.[‹ÆŽÒHÞ–¼Ì]
    ,‚l‚e.[’P‰¿’PˆÊ]
    ,‚l‚e.[”­’’PˆÊ]
    ,‚l‚e.[“X•ÜŽd“ü’P‰¿]
    ,‚l‚e.[Žd“ü’P‰¿]
    ,‚l‚e.[”­’“ü”]
    ,‚l‚e.[”­’”—Ê]
    ,‚l‚e.[”­’”—Ê_“ü”l—¶]
    ,‚l‚e.[Žd“ü”—Ê]
    ,‚l‚e.[“X•ÜŽd“ü‹àŠz]
    ,‚l‚e.[Žd“ü‹àŠz]
    ,‚l‚e.[Žd“ü”—Ê•„†]
    ,‚l‚e.[Žd“ü”—Ê_•„†–³]
    ,‚l‚e.[“X•ÜŽd“ü‹àŠz_•„†–³]
    ,‚l‚e.[Žd“ü‹àŠz_•„†–³]
    ,‚l‚e.[”­’‘Œ“”[•i‘”Ô†]
    ,‚l‚e.[ŽÀŽ{“ú]
    ,REPLACE(‚l‚e.[ŽÀŽ{“ú], '/', '') AS ŽÀŽ{“ú_FAX—p
    ,‚l‚e.[HŽí–¼]
    ,‚l‚e.[’ñ‹ŸŽžŠÔCD]
    ,‚l‚e.[’ñ‹ŸŽžŠÔ–¼Ì]
    ,‚l‚e.[—¿—–¼]
    ,‚l‚e.[”­’ŽÒ]
    ,‚l‚e.[Ó”CŽÒ]
    ,‚l‚e.[Ž©ŽÐŠÇ—€–Ú]
    ,‚l‚e.[”­’‘Œ“”[•i‘‡Œv‹àŠz]
    ,‚l‚e.[”­’‘Œ“”[•i‘–¾×”]
    ,‚l‚e.[”[•i“úŽžºÒÝÄ]
    ,‚l‚e.[Žx•¥Šú“úºÒÝÄ]
    ,‚l‚e.[Žx•¥•û–@ºÒÝÄ]
    ,‚l‚e.[’‹LºÒÝÄ1]
    ,‚l‚e.[’‹LºÒÝÄ2]
    ,‚l‚e.[Žó—ÌŒŸ•iŠé‹Æ–¼ºÒÝÄ]
    ,‚l‚e.[‰ñ——‡ºÒÝÄ]
    ,‚l‚e.[’ •\•ÛŠÇºÒÝÄ]
    ,‚l‚e.[‰ñ——‡TºÒÝÄ]
    ,ISNULL(‚l‚e.[’ñ‹ŸŽžŠÔ–¼Ì],'') + 'E' + ISNULL(‚l‚e.[HŽí–¼],'') + 'E' + ISNULL(‚l‚e.[—¿—–¼],'') AS ’ñ‹ŸŽžŠÔ_HŽí_—¿—–¼
    ,ISNULL(‚l‚e.[Ž©ŽÐŠÇ—€–Ú],'') + 'E' + ISNULL(‚l‚e.[Šé‹ÆHÞCD],'') AS Ž©ŽÐŠÇ—€–Ú_Šé‹Æ¤•iƒR[ƒh
    ,‚l‚e.[“E—vCD]
    ,‚l‚e.[“E—v•¶Œ¾]
    ,‚g‚e.[”[•iæCD]
    ,‚g‚e.[”[•iæ–¼Ì]
    ,‚g‚e.[”[•iæZŠ]
    ,‚g‚e.[“X•Ü“`•[‡Œv‹àŠz]
    ,‚g‚e.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]
    ,‚g‚e.[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]
    ,‚g‚e.[“`•[‡Œv‹àŠz]
    ,‚g‚e.[“`•[ŠOÅ‘ÎÛ‹àŠz]
    ,‚g‚e.[“`•[ŠOÅÁ”ïÅ‹àŠz]
    ,‚g‚e.[“`•[‹àŠz•„†]
    ,‚g‚e.[“X•Ü“`•[‡Œv‹àŠz_•„†–³]
    ,‚g‚e.[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³]
    ,‚g‚e.[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³]
    ,‚g‚e.[“`•[‡Œv‹àŠz_•„†–³]
    ,‚g‚e.[“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³]
    ,‚g‚e.[“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³]
    ,‚g‚e.[”z‘—ÊßÀ°ÝCD]
    ,‚g‚e.[”z‘—ÊßÀ°Ý–¼Ì]
    ,‚g‚e.[XV“ú•t]
    ,'' AS [‹ó•¶Žš]
 FROM [W_DL_TMP_“üo‰×—\’è“`•[HF] AS ‚g‚e WITH(NOLOCK)
INNER JOIN [W_DL_TMP_“üo‰×—\’è“`•[MF] AS ‚l‚e WITH(NOLOCK)
   ON ‚l‚e.[AspitID] = ‚g‚e.[AspitID]
  AND ‚l‚e.[ì¬“úŽž] = ‚g‚e.[ì¬“úŽž]
  AND ‚l‚e.[ƒpƒ^[ƒ“CD] = ‚g‚e.[ƒpƒ^[ƒ“CD]
  AND ‚l‚e.[Šé‹ÆCD] = ‚g‚e.[Šé‹ÆCD]
  AND ‚l‚e.[Šé‹Æ“`•[”Ô†] = ‚g‚e.[Šé‹Æ“`•[”Ô†]


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

