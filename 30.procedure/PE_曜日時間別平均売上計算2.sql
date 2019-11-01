/*-------------------------------------------------------------------*/
/*  ˆ—“à—e      : E_¼ÌÄ”„ãŠ„‡F‚Ìì¬                             */
/*  –¼Ì          : PE_—j“úŽžŠÔ•Ê•½‹Ï”„ãŒvŽZ2                       */
/*                                                                   */
/*  ˆø”          : apintKigyoCd     : Šé‹ÆCD                        */
/*                : apintTenpoCd     : “X•ÜCD                        */
/*                : UserId           : ƒ†[ƒUID                      */
/*                                                                   */
/*  ì¬“ú        : 2012/06/27                                       */
/*  ì¬ŽÒ        : M.Esaki                                          */
/*                                                                   */
/*  XV—š—ð      : Rev 12.6.27 V‹Î‘ÓŠÇ—4ŽŸƒtƒF[ƒY‘Î‰ž by ]è    */
/*-------------------------------------------------------------------*/

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PE_—j“úŽžŠÔ•Ê•½‹Ï”„ãŒvŽZ2
GO

CREATE PROCEDURE PE_—j“úŽžŠÔ•Ê•½‹Ï”„ãŒvŽZ2
        @apintKigyoCd   NUMERIC(8,0),           -- Šé‹ÆCD
        @apintTenpoCd   NUMERIC(4,0),           -- “X•ÜCD
        @UserId         varchar(8)              -- ƒ†[ƒUID
AS


        DELETE FROM E_¼ÌÄ”„ãŠ„‡F WHERE Šé‹ÆCD = @apintKigyoCd AND “X•ÜCD = @apintTenpoCd

        IF @@error <> 0 GOTO Error_RollBack

        INSERT INTO E_¼ÌÄ”„ãŠ„‡F ( 
                                    Šé‹ÆCD,
                                    “X•ÜCD,
                                    ŽžŠÔ,
                                    •ª,
                                    —j“ú,
                                    O•½‹Ï”„ã‹àŠz,
                                    O‹àŠz\¬”ä,
                                    O•½‹Ï”„ã‹q”,
                                    O‹q”\¬”ä,
                                    S•½‹Ï”„ã‹àŠz,
                                    S‹àŠz\¬”ä,
                                    S•½‹Ï”„ã‹q”,
                                    S‹q”\¬”ä,
                                    Õ°»ÞID,
                                    XV“ú•t
                                   )
        SELECT  A_“ú•ÊŽžŠÔ”„ãF.Šé‹ÆCD,
                A_“ú•ÊŽžŠÔ”„ãF.“X•ÜCD,
                A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ,
                CASE WHEN •ªÍŽžŠÔ’PˆÊ=1 THEN A_“ú•ÊŽžŠÔ”„ãF.•ª ELSE 0 END AS •ª,
                A_“ú•Ê”„ãF.—j“ú‹æ•ª AS —j“ú,
                ROUND(SUM(O‹àŠz)/WK_“ú”.Œ”,0) AS O•½‹Ï”„ã‹àŠz,
                ROUND(CASE WHEN WE_—j“ú•Ê•½‹Ï”„ã.O•½‹Ï”„ã=0 THEN 0 ELSE ROUND(SUM(O‹àŠz)/WK_“ú”.Œ”,0)/ROUND(WE_—j“ú•Ê•½‹Ï”„ã.O•½‹Ï”„ã,0) END,4) AS O‹àŠz\¬”ä,
                ROUND(SUM(O‹q”)/WK_“ú”.Œ”,0) AS O•½‹Ï”„ã‹q”,
                ROUND(CASE WHEN WE_—j“ú•Ê•½‹Ï”„ã.O•½‹Ï‹q”=0 THEN 0 ELSE ROUND(SUM(O‹q”)/WK_“ú”.Œ”,0)/ROUND(WE_—j“ú•Ê•½‹Ï”„ã.O•½‹Ï‹q”,0) END,4) AS O‹q”\¬”ä,
                ROUND(SUM(S‹àŠz)/WK_“ú”.Œ”,0) AS S•½‹Ï”„ã‹àŠz,
                ROUND(CASE WHEN WE_—j“ú•Ê•½‹Ï”„ã.S•½‹Ï”„ã=0 THEN 0 ELSE ROUND(SUM(S‹àŠz)/WK_“ú”.Œ”,0)/ROUND(WE_—j“ú•Ê•½‹Ï”„ã.S•½‹Ï”„ã,0) END,4) AS S‹àŠz\¬”ä,
                ROUND(SUM(S‹q”)/WK_“ú”.Œ”,0) AS S•½‹Ï”„ã‹q”,
                ROUND(CASE WHEN WE_—j“ú•Ê•½‹Ï”„ã.S•½‹Ï‹q”=0 THEN 0 ELSE ROUND(SUM(S‹q”)/WK_“ú”.Œ”,0)/ROUND(WE_—j“ú•Ê•½‹Ï”„ã.S•½‹Ï‹q”,0) END,4) AS S‹q”\¬”ä,
                @UserId,
                REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
        FROM
                    A_“ú•ÊŽžŠÔ”„ãF INNER JOIN A_“ú•Ê”„ãF 
                ON  A_“ú•Ê”„ãF.Šé‹ÆCD= A_“ú•ÊŽžŠÔ”„ãF.Šé‹ÆCD
                AND A_“ú•Ê”„ãF.“X•ÜCD= A_“ú•ÊŽžŠÔ”„ãF.“X•ÜCD
                AND A_“ú•Ê”„ãF.”„ã“ú= A_“ú•ÊŽžŠÔ”„ãF.”„ã“ú
                    INNER JOIN VM_“X•Ü•Ê‹Î‘ÓÝ’è 
                ON  A_“ú•ÊŽžŠÔ”„ãF.Šé‹ÆCD = VM_“X•Ü•Ê‹Î‘ÓÝ’è.Šé‹ÆCD 
                AND A_“ú•ÊŽžŠÔ”„ãF.“X•ÜCD = VM_“X•Ü•Ê‹Î‘ÓÝ’è.“X•ÜCD 
                    INNER JOIN
                        (SELECT    Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª, 
                                   (CASE WHEN COUNT(Šé‹ÆCD)=0 THEN 1 ELSE CASE WHEN COUNT(Šé‹ÆCD)>=3 THEN 2 ELSE COUNT(Šé‹ÆCD) END END) AS Œ”
                         FROM      A_“ú•Ê”„ãF 
                         WHERE     ”„ã“ú BETWEEN 
                                           SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                       AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                         GROUP BY  Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª) WK_“ú”
                ON  WK_“ú”.Šé‹ÆCD = A_“ú•ÊŽžŠÔ”„ãF.Šé‹ÆCD
                AND WK_“ú”.“X•ÜCD = A_“ú•ÊŽžŠÔ”„ãF.“X•ÜCD
                AND WK_“ú”.—j“ú‹æ•ª = A_“ú•Ê”„ãF.—j“ú‹æ•ª
                    INNER JOIN WE_—j“ú•Ê•½‹Ï”„ã 
                ON  A_“ú•Ê”„ãF.Šé‹ÆCD= WE_—j“ú•Ê•½‹Ï”„ã.Šé‹ÆCD
                AND A_“ú•Ê”„ãF.“X•ÜCD= WE_—j“ú•Ê•½‹Ï”„ã.“X•ÜCD
                AND A_“ú•Ê”„ãF.—j“ú‹æ•ª= WE_—j“ú•Ê•½‹Ï”„ã.—j“ú‹æ•ª
        WHERE
                    A_“ú•ÊŽžŠÔ”„ãF.”„ã“ú BETWEEN 
                                             SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                         AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                AND NOT CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.Šé‹ÆCD)+A_“ú•ÊŽžŠÔ”„ãF.”„ã“ú+CONVERT(varchar,A_“ú•Ê”„ãF.“X•ÜCD) 
                    IN (
                        SELECT CONVERT(varchar,A_“ú•Ê”„ãF.Šé‹ÆCD)+MIN(”„ã“ú)+CONVERT(varchar,A_“ú•Ê”„ãF.“X•ÜCD) AS ”„ã“ú 
                        FROM 
                             (SELECT * FROM A_“ú•Ê”„ãF 
                               WHERE  ”„ã“ú BETWEEN 
                                               SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                 AND  SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                                 AND  Šé‹ÆCD = @apintKigyoCd AND “X•ÜCD = @apintTenpoCd 
                             ) A_“ú•Ê”„ãF
                        INNER JOIN
                             (SELECT    Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª,MAX(ƒ”„ã) AS ƒ”„ã, COUNT(Šé‹ÆCD) AS Œ” 
                                FROM    A_“ú•Ê”„ãF
                               WHERE    ”„ã“ú BETWEEN 
                                                 SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                             AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                               GROUP BY Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª) MAX_”„ã 
                        ON
                                     A_“ú•Ê”„ãF.Šé‹ÆCD= MAX_”„ã.Šé‹ÆCD
                                 AND A_“ú•Ê”„ãF.“X•ÜCD= MAX_”„ã.“X•ÜCD
                                 AND A_“ú•Ê”„ãF.—j“ú‹æ•ª= MAX_”„ã.—j“ú‹æ•ª
                                 AND A_“ú•Ê”„ãF.ƒ”„ã= MAX_”„ã.ƒ”„ã
                                 AND Œ” > 3
                        WHERE    A_“ú•Ê”„ãF.”„ã“ú BETWEEN 
                                                   SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                               AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                        GROUP BY A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD, MAX_”„ã.“X•ÜCD, A_“ú•Ê”„ãF.—j“ú‹æ•ª
                        UNION
                        SELECT CONVERT(varchar,A_“ú•Ê”„ãF.Šé‹ÆCD)+MIN(”„ã“ú)+CONVERT(varchar,A_“ú•Ê”„ãF.“X•ÜCD) AS ”„ã“ú 
                        FROM 
                             (SELECT * FROM A_“ú•Ê”„ãF 
                               WHERE  ”„ã“ú BETWEEN 
                                               SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                           AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                                  AND Šé‹ÆCD = @apintKigyoCd 
                                  AND “X•ÜCD = @apintTenpoCd 
                             ) A_“ú•Ê”„ãF
                        INNER JOIN
                             (SELECT    Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª,MIN(ƒ”„ã) AS ƒ”„ã, COUNT(Šé‹ÆCD) AS Œ” 
                                FROM    A_“ú•Ê”„ãF
                               WHERE    ”„ã“ú BETWEEN 
                                                 SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                             AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                               GROUP BY Šé‹ÆCD, “X•ÜCD, —j“ú‹æ•ª) MIN_”„ã 
                        ON
                                     A_“ú•Ê”„ãF.Šé‹ÆCD= MIN_”„ã.Šé‹ÆCD
                                 AND A_“ú•Ê”„ãF.“X•ÜCD= MIN_”„ã.“X•ÜCD
                                 AND A_“ú•Ê”„ãF.—j“ú‹æ•ª= MIN_”„ã.—j“ú‹æ•ª
                                 AND A_“ú•Ê”„ãF.ƒ”„ã= MIN_”„ã.ƒ”„ã
                                 AND Œ” > 2
                        WHERE    A_“ú•Ê”„ãF.”„ã“ú BETWEEN 
                                                      SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
                                                  AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                        GROUP BY A_“ú•Ê”„ãF.Šé‹ÆCD,A_“ú•Ê”„ãF.“X•ÜCD, MIN_”„ã.“X•ÜCD, A_“ú•Ê”„ãF.—j“ú‹æ•ª
                       )
                AND CASE WHEN RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ),2) + ':' + RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.•ª),2) < VM_“X•Ü•Ê‹Î‘ÓÝ’è.ŠJŽnŽžŠÔ THEN
                                RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ+24),2) + ':' + RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.•ª),2) 
                    ELSE      RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ),2) + ':' + RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.•ª),2)
                    END 
                    >= VM_“X•Ü•Ê‹Î‘ÓÝ’è.ŠJŽnŽžŠÔ 
                AND CASE WHEN RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ),2) + ':' + RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.•ª),2) < VM_“X•Ü•Ê‹Î‘ÓÝ’è.ŠJŽnŽžŠÔ THEN
                                RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ+24),2) + ':' + RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.•ª),2) 
                    ELSE      RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ),2) + ':' + RIGHT('00' + CONVERT(varchar,A_“ú•ÊŽžŠÔ”„ãF.•ª),2) 
                    END 
                    < CASE WHEN VM_“X•Ü•Ê‹Î‘ÓÝ’è.ŠJŽnŽžŠÔ >= VM_“X•Ü•Ê‹Î‘ÓÝ’è.I—¹ŽžŠÔ THEN 
                                RIGHT('00' + LEFT(VM_“X•Ü•Ê‹Î‘ÓÝ’è.I—¹ŽžŠÔ,2)+24,2) + ':' + RIGHT(VM_“X•Ü•Ê‹Î‘ÓÝ’è.I—¹ŽžŠÔ,2)
                      ELSE      VM_“X•Ü•Ê‹Î‘ÓÝ’è.I—¹ŽžŠÔ 
                      END
                AND A_“ú•ÊŽžŠÔ”„ãF.Šé‹ÆCD = @apintKigyoCd 
                AND A_“ú•ÊŽžŠÔ”„ãF.“X•ÜCD = @apintTenpoCd
        GROUP BY A_“ú•ÊŽžŠÔ”„ãF.Šé‹ÆCD, A_“ú•ÊŽžŠÔ”„ãF.“X•ÜCD, A_“ú•ÊŽžŠÔ”„ãF.ŽžŠÔ,
                CASE WHEN •ªÍŽžŠÔ’PˆÊ=1 THEN 
                                A_“ú•ÊŽžŠÔ”„ãF.•ª 
                ELSE      0 
                END,
                A_“ú•Ê”„ãF.—j“ú‹æ•ª,WK_“ú”.Œ”,
                WE_—j“ú•Ê•½‹Ï”„ã.O•½‹Ï”„ã,WE_—j“ú•Ê•½‹Ï”„ã.O•½‹Ï‹q”,WE_—j“ú•Ê•½‹Ï”„ã.S•½‹Ï”„ã,WE_—j“ú•Ê•½‹Ï”„ã.S•½‹Ï‹q”

        IF @@error <> 0 GOTO Error_RollBack

        RETURN 0

/* ƒGƒ‰[Žžˆ— */
Error_RollBack:

        RETURN 99

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

