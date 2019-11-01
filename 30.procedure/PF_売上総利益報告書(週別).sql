if exists (select * from dbo.sysobjects where id = object_id(N'[PF_”„ã‘—˜‰v•ñ‘_T•Ê]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PF_”„ã‘—˜‰v•ñ‘_T•Ê
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE PF_”„ã‘—˜‰v•ñ‘_T•Ê
     @intKigyouCd int
    ,@intNendo int
    ,@intSyuuCd int
    ,@vcrTenpoCd varchar(4000)
    ,@intTenpoKbn int
    ,@intKidouKbn int
    ,@intSortKbn int

AS
/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼@: PF_”„ã‘—˜‰v•ñ‘_T•Ê
//  ”Å”@@: 001
//  ‹@”\ŠT—v: ”„ã‘—˜‰v•ñ‘(T•Ê)ƒf[ƒ^æ“¾
//  ˆø”@@: @intKigyouCd int          : Šé‹ÆCD
//  @@@@: @intNendo int             : ”N“x
//  @@@@: @intSyuuCd int            : TCD
//  @@@@: @vcrTenpoCd varchar(4000) : “X•ÜCD
//  @@@@: @intTenpoKbn int          : “X•Ü‹æ•ª
//  @@@@: @intKidouKbn int          : ‹N“®‹æ•ª
//  @@@@: (0:T•Ê 1:“X•ÜET•Ê)  
//  @@@@: @intSortKbn int           : ƒ\[ƒg‡(0:‹Æ‘Ô 1:’n‹æ)
//  –ß‚è’l@:
//  ”õl@@:
//  XV—š—ğ: 2002/04/10     Rev 1.0.0 by “c‘ã
//  XV—š—ğ: 2003/11/25     Rev 3.11.25 by R‘º
//  XV—š—ğ: 2008/01/11     Rev 8.1.11 T•Ê’ •[‚É•¡”“X•Ü‘I‘ğ‚µ‚½ê‡‚Ì•s‹ï‡‚É‘Î‰ by ˆÀ”{
//ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ*/

SET NoCount ON

/*------------------*/
/*       ’è‹`       */
/*------------------*/

--M_Šé‹Æİ’èî•ñ
DECLARE @intWeekFirst int               --TŠJn—j“ú
DECLARE @vcrNendoKaishi varchar(5)      --”N“xŠJn
DECLARE @intKessanTsuki int             --ŒˆZŒ
DECLARE @intKessanbi int                --ŒˆZ“ú
DECLARE @intNendoFlg int                --”N“xƒtƒ‰ƒO
DECLARE @intGetsudoFlg int              --Œ“xƒtƒ‰ƒO

DECLARE @vcrTaisyoubiFrom varchar(10)   --”N“xŠJn“ú
DECLARE @vcrTaisyoubiTo varchar(10)     --”N“xI—¹“ú
DECLARE @vcrDate varchar(10)            --ˆ—‘ÎÛ“ú
DECLARE @intWeekEnd int                 --TI—¹—j“ú
DECLARE @intIndex int                   --•¶š—ñŠJnƒCƒ“ƒfƒbƒNƒX

/*------------------*/
/*       ˆ—       */
/*------------------*/

--ˆêƒe[ƒuƒ‹ì¬
CREATE TABLE #TCDÃ°ÌŞÙ(
     “ú•t varchar(10)
    ,—j“ú‹æ•ª int
    ,TCD int
)
CREATE TABLE #‘I‘ğ“X•Ü(
    “X•ÜCD numeric(8,0)
)
CREATE TABLE #”„ã‘—˜‰v•ñ‘(
     “X•ÜCD int
    ,“X•Ü–¼Ì varchar(50)
    ,TCD int
    ,TŠJn“ú varchar(10)
    ,ƒ”„ã numeric(12,0)
    ,‘OT’I‰µ‹àŠz numeric(12,0)
    ,¡T’I‰µ‹àŠz numeric(12,0)
    ,“`•[‡Œv‹àŠz numeric(12,0)
    ,”„ãŒ´‰¿‹àŠz numeric(12,0)
)

--‘I‘ğ“X•Ü‚ğƒe[ƒuƒ‹‚ÉŠi”[
IF @vcrTenpoCd <> 'NOSELECT'
BEGIN
    SET @intIndex = CHARINDEX(',',@vcrTenpoCd)
    WHILE @intIndex <> 0 
    BEGIN
        INSERT INTO #‘I‘ğ“X•Ü VALUES(LEFT(@vcrTenpoCd,@intIndex-1))
        SET @vcrTenpoCd = RIGHT(@vcrTenpoCd,LEN(@vcrTenpoCd)-@intIndex)
        SET @intIndex = CHARINDEX(',',@vcrTenpoCd)
    END
    INSERT INTO #‘I‘ğ“X•Ü VALUES(@vcrTenpoCd)
END

--M_Šé‹Æ‚Ìî•ñ‚ğæ“¾
SELECT
     @intWeekFirst = T‰—j“ú
    ,@vcrNendoKaishi = T‰“ú
    ,@intKessanTsuki = ŒˆZŒ
    ,@intKessanbi = ŒˆZ“ú
    ,@intNendoFlg = ”N“xÌ×¸Ş
    ,@intGetsudoFlg = Œ“xÌ×¸Ş
FROM
    M_Šé‹Æ
WHERE
    Šé‹ÆCD = @intKigyouCd

--”ÍˆÍ‚Ìæ“¾                                       
SELECT
     @vcrTaisyoubiFrom = ŠJn“ú
    ,@vcrTaisyoubiTo = I—¹“ú
FROM
    dbo.fn_GetNendoHanni(@intNendo,@intWeekFirst,@vcrNendoKaishi,@intKessanTsuki
        ,@intKessanbi,@intNendoFlg,@intGetsudoFlg)

--‹N“®‹æ•ª‚ª1‚Ìê‡‚Íw’èT‚Ì––“ú‚Ü‚Å
IF @intKidouKbn = 1
    SET @vcrTaisyoubiTo = REPLACE(CONVERT(varchar(10),DATEADD(d,-1,DATEADD(d
        ,7 * CONVERT(int,RIGHT(CONVERT(varchar(6),@intSyuuCD),2))
        ,CONVERT(datetime,@vcrTaisyoubiFrom))),120),'-','/')
        
SET @vcrDate = @vcrTaisyoubiFrom
WHILE @vcrDate <= @vcrTaisyoubiTo
BEGIN
    INSERT INTO #TCDÃ°ÌŞÙ(
         “ú•t
        ,—j“ú‹æ•ª
        ,TCD
    )VALUES(
         @vcrDate
        ,DATEPART(weekday,@vcrDate)
        ,dbo.fn_GetWeekCd(@vcrDate,@intWeekFirst,@vcrNendoKaishi,@intKessanTsuki
            ,@intKessanbi,@intNendoFlg,@intGetsudoFlg)
    )
    SET @vcrDate = REPLACE(CONVERT(varchar(10),DATEADD(d,1,@vcrDate),120),'-','/')
END

--T’I‰µ“ú‚Ìİ’è(T‚ÌI—¹“ú)
IF @intWeekFirst = 1
    SET @intWeekEnd = 7
ELSE
    SET @intWeekEnd = @intWeekFirst - 1

INSERT INTO #”„ã‘—˜‰v•ñ‘(
     “X•ÜCD
    ,“X•Ü–¼Ì
    ,TCD
    ,TŠJn“ú
    ,ƒ”„ã
    ,‘OT’I‰µ‹àŠz
    ,¡T’I‰µ‹àŠz
    ,“`•[‡Œv‹àŠz
    ,”„ãŒ´‰¿‹àŠz
)SELECT
    M_“X•Ü.“X•ÜCD,M_“X•Ü.“X•Ü–¼Ì,#TCDÃ°ÌŞÙ.TCD
    ,MIN(#TCDÃ°ÌŞÙ.“ú•t) AS TŠJn“ú
    ,ISNULL(SUM(A_“ú•Ê”„ãF.ƒ”„ã),0) AS ƒ”„ã
    ,ISNULL(SUM(G_’I‰µF_‘OT.’I‰µ‹àŠz),0) AS ‘OT’I‰µ‹àŠz
    ,ISNULL(SUM(G_’I‰µF.’I‰µ‹àŠz),0) AS ¡T’I‰µ‹àŠz
    ,ISNULL(SUM(S_d“ü“`•[HF.“`•[‡Œv‹àŠz),0) AS “`•[‡Œv‹àŠz
    ,CASE
        WHEN SUM(G_’I‰µF_‘OT.’I‰µ‹àŠz) IS NULL OR SUM(G_’I‰µF.’I‰µ‹àŠz) IS NULL THEN
            ISNULL(SUM(S_d“ü“`•[HF.“`•[‡Œv‹àŠz),0)
        ELSE ISNULL(SUM(G_’I‰µF_‘OT.’I‰µ‹àŠz),0)
            + ISNULL(SUM(S_d“ü“`•[HF.“`•[‡Œv‹àŠz),0)
            - ISNULL(SUM(G_’I‰µF.’I‰µ‹àŠz),0)
     END AS ”„ãŒ´‰¿‹àŠz
FROM 
    #TCDÃ°ÌŞÙ 
    INNER JOIN M_“X•Ü
    ON 1=1
    LEFT JOIN A_“ú•Ê”„ãF
    ON (M_“X•Ü.Šé‹ÆCD = A_“ú•Ê”„ãF.Šé‹ÆCD
    AND M_“X•Ü.“X•ÜCD = A_“ú•Ê”„ãF.“X•ÜCD
    AND #TCDÃ°ÌŞÙ.“ú•t = A_“ú•Ê”„ãF.”„ã“ú)
    LEFT JOIN 
    (
        SELECT
             G_’I‰µF.Šé‹ÆCD,G_’I‰µF.“X•ÜCD
            ,G_’I‰µF.”NŒ“ú,SUM(G_’I‰µF.’I‰µ‹àŠz) AS ’I‰µ‹àŠz
        FROM
            G_’I‰µF INNER JOIN M_Šé‹ÆHŞ
            ON (G_’I‰µF.Šé‹ÆCD = M_Šé‹ÆHŞ.Šé‹ÆCD
            AND G_’I‰µF.Šé‹ÆHŞCD = M_Šé‹ÆHŞ.Šé‹ÆHŞCD)
            INNER JOIN M_‘å•ª—Ş
            ON (M_Šé‹ÆHŞ.Šé‹ÆCD = M_‘å•ª—Ş.Šé‹ÆCD
            AND M_Šé‹ÆHŞ.‘å•ª—ŞCD = M_‘å•ª—Ş.‘å•ª—ŞCD)
            INNER JOIN M_‰È–Ú
            ON (M_‘å•ª—Ş.Šé‹ÆCD = M_‰È–Ú.Šé‹ÆCD
            AND M_‘å•ª—Ş.‰È–ÚCD = M_‰È–Ú.‰È–ÚCD)
        WHERE
            M_‰È–Ú.Œo”ï‹æ•ª <>1
        GROUP BY
            G_’I‰µF.Šé‹ÆCD,G_’I‰µF.“X•ÜCD,G_’I‰µF.”NŒ“ú
    ) AS G_’I‰µF_‘OT
    ON (M_“X•Ü.Šé‹ÆCD = G_’I‰µF_‘OT.Šé‹ÆCD
    AND M_“X•Ü.“X•ÜCD = G_’I‰µF_‘OT.“X•ÜCD
    AND #TCDÃ°ÌŞÙ.“ú•t = REPLACE(CONVERT(varchar(10),DATEADD(d,7
        ,CONVERT(datetime,G_’I‰µF_‘OT.”NŒ“ú)),120),'-','/')
    AND #TCDÃ°ÌŞÙ.—j“ú‹æ•ª = @intWeekEnd)
    LEFT JOIN 
    (
        SELECT
             G_’I‰µF.Šé‹ÆCD,G_’I‰µF.“X•ÜCD
            ,G_’I‰µF.”NŒ“ú,SUM(G_’I‰µF.’I‰µ‹àŠz) AS ’I‰µ‹àŠz
        FROM
            G_’I‰µF INNER JOIN M_Šé‹ÆHŞ
            ON (G_’I‰µF.Šé‹ÆCD = M_Šé‹ÆHŞ.Šé‹ÆCD
            AND G_’I‰µF.Šé‹ÆHŞCD = M_Šé‹ÆHŞ.Šé‹ÆHŞCD)
            INNER JOIN M_‘å•ª—Ş
            ON (M_Šé‹ÆHŞ.Šé‹ÆCD = M_‘å•ª—Ş.Šé‹ÆCD
            AND M_Šé‹ÆHŞ.‘å•ª—ŞCD = M_‘å•ª—Ş.‘å•ª—ŞCD)
            INNER JOIN M_‰È–Ú
            ON (M_‘å•ª—Ş.Šé‹ÆCD = M_‰È–Ú.Šé‹ÆCD
            AND M_‘å•ª—Ş.‰È–ÚCD = M_‰È–Ú.‰È–ÚCD)
        WHERE
            M_‰È–Ú.Œo”ï‹æ•ª <>1 
        GROUP BY
            G_’I‰µF.Šé‹ÆCD,G_’I‰µF.“X•ÜCD,G_’I‰µF.”NŒ“ú
    ) AS G_’I‰µF
    ON (M_“X•Ü.Šé‹ÆCD = G_’I‰µF.Šé‹ÆCD
    AND M_“X•Ü.“X•ÜCD = G_’I‰µF.“X•ÜCD
    AND #TCDÃ°ÌŞÙ.“ú•t = G_’I‰µF.”NŒ“ú
    AND #TCDÃ°ÌŞÙ.—j“ú‹æ•ª = @intWeekEnd)
    LEFT JOIN
    (
        SELECT
             S_d“ü“`•[HF.“X•ÜCD
            ,S_d“ü“`•[HF.¸Zd“ü“ú
            ,CASE
                WHEN @intTenpoKbn = 0 THEN SUM(S_d“ü“`•[HF.“X•Ü“`•[‡Œv‹àŠz)
                ELSE SUM(S_d“ü“`•[HF.“`•[‡Œv‹àŠz)
             END AS “`•[‡Œv‹àŠz
        FROM (
            SELECT
                Šé‹ÆCD,“X•ÜCD,¸Zd“ü“ú,‰È–ÚCD,“X•Ü“`•[‡Œv‹àŠz,“`•[‡Œv‹àŠz
            FROM
                S_d“ü“`•[HF
            WHERE
                Šé‹ÆCD = @intKigyouCd
            UNION
            SELECT
                Šé‹ÆCD,“X•ÜCD,¸Zd“ü“ú,‰È–ÚCD,“X•Ü“`•[‡Œv‹àŠz,“`•[‡Œv‹àŠz
            FROM
                BK_d“ü“`•[HF
            WHERE
                Šé‹ÆCD = @intKigyouCd
            ) AS S_d“ü“`•[HF INNER JOIN M_‰È–Ú
            ON (S_d“ü“`•[HF.Šé‹ÆCD = M_‰È–Ú.Šé‹ÆCD
            AND S_d“ü“`•[HF.‰È–ÚCD = M_‰È–Ú.‰È–ÚCD)
        WHERE
            M_‰È–Ú.Œo”ï‹æ•ª <> 1
        GROUP BY
            S_d“ü“`•[HF.“X•ÜCD,S_d“ü“`•[HF.¸Zd“ü“ú
    ) AS S_d“ü“`•[HF
    ON (M_“X•Ü.“X•ÜCD = S_d“ü“`•[HF.“X•ÜCD
    AND #TCDÃ°ÌŞÙ.“ú•t = S_d“ü“`•[HF.¸Zd“ü“ú)
WHERE
    M_“X•Ü.Šé‹ÆCD = @intKigyouCd
    AND (M_“X•Ü.“X•ÜCD IN (SELECT “X•ÜCD FROM #‘I‘ğ“X•Ü)
    OR (@vcrTenpoCd = 'NOSELECT' AND M_“X•Ü.“X•Ü‹æ•ª = 0))
GROUP BY
    M_“X•Ü.“X•ÜCD,#TCDÃ°ÌŞÙ.TCD,M_“X•Ü.“X•Ü–¼Ì

IF @intKidouKbn = 0 
BEGIN    
    IF @vcrTenpoCd <> 'NOSELECT'
        SELECT * FROM #”„ã‘—˜‰v•ñ‘
		order by “X•ÜCD, TCD
    ELSE
        SELECT * FROM #”„ã‘—˜‰v•ñ‘
        UNION
        SELECT
             9999 AS “X•ÜCD
            ,'' AS “X•Ü–¼Ì
            ,TCD
            ,TŠJn“ú
            ,SUM(ƒ”„ã) AS ƒ”„ã
            ,SUM(‘OT’I‰µ‹àŠz) AS ‘OT’I‰µ‹àŠz
            ,SUM(¡T’I‰µ‹àŠz) AS ¡T’I‰µ‹àŠz
            ,SUM(“`•[‡Œv‹àŠz) AS “`•[‡Œv‹àŠz
            ,SUM(”„ãŒ´‰¿‹àŠz) AS ”„ãŒ´‰¿‹àŠz
        FROM
            #”„ã‘—˜‰v•ñ‘
        GROUP BY
            TCD,TŠJn“ú
        ORDER BY
            “X•ÜCD,TCD
END
ELSE
BEGIN
    SELECT 
         T.“X•ÜCD
        ,T.“X•Ü–¼Ì
        ,CASE
            WHEN @intSortKbn = 0 THEN M_“X•Ü.‹Æ‘ÔCD
            ELSE M_“X•Ü.’n‹æCD
        END AS ¸ŞÙ°ÌßCD
        ,CASE
            WHEN @intSortKbn = 0 THEN M_‹Æ‘Ô.‹Æ‘Ô–¼Ì
            ELSE M_’n‹æ.’n‹æ–¼Ì
        END AS ¸ŞÙ°Ìß–¼Ì
        ,T.ƒ”„ã
        ,T.‘OT’I‰µ‹àŠz
        ,T.¡T’I‰µ‹àŠz
        ,T.“`•[‡Œv‹àŠz
        ,T.”„ãŒ´‰¿‹àŠz
        ,—İŒv.ƒ”„ã AS ƒ”„ã—İŒv
        ,—İŒv.”„ãŒ´‰¿‹àŠz AS ”„ãŒ´‰¿‹àŠz—İŒv
    FROM (
        SELECT
            *
        FROM
            #”„ã‘—˜‰v•ñ‘
        WHERE
            TCD = @intSyuuCd
        ) AS T INNER JOIN (
        SELECT
             “X•ÜCD
            ,SUM(ƒ”„ã) AS ƒ”„ã
            ,SUM(”„ãŒ´‰¿‹àŠz) AS ”„ãŒ´‰¿‹àŠz
        FROM
            #”„ã‘—˜‰v•ñ‘
        GROUP BY
            “X•ÜCD
        ) AS —İŒv
        ON T.“X•ÜCD = —İŒv.“X•ÜCD
        INNER JOIN M_“X•Ü
        ON (M_“X•Ü.Šé‹ÆCD = @intKigyouCd
        AND T.“X•ÜCD = M_“X•Ü.“X•ÜCD)
        LEFT JOIN M_’n‹æ
        ON (M_“X•Ü.Šé‹ÆCD = M_’n‹æ.Šé‹ÆCD
        AND M_“X•Ü.’n‹æCD = M_’n‹æ.’n‹æCD)
        LEFT JOIN M_‹Æ‘Ô
        ON (M_“X•Ü.Šé‹ÆCD = M_‹Æ‘Ô.Šé‹ÆCD
        AND M_“X•Ü.‹Æ‘ÔCD = M_‹Æ‘Ô.‹Æ‘ÔCD)
    ORDER BY
        CASE
            WHEN @intSortKbn = 0 THEN M_“X•Ü.‹Æ‘ÔCD
            ELSE M_“X•Ü.’n‹æCD
        END
        ,T.“X•ÜCD
END


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

