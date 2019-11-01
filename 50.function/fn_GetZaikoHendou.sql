if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetZaikoHendou]') and OBJECTPROPERTY(id, N'IsTableFunction') = 1)
DROP FUNCTION fn_GetZaikoHendou
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetZaikoHendou(
     @intKigyouCd int
    ,@intTenpoCd int
    ,@intBumonCd int
    ,@vcrDateFrom varchar(10)
    ,@vcrDateTo varchar(10)
    ,@vcrSyokuzaiCd varchar(13)
)
RETURNS @GetZaikoHendou TABLE (
     婇嬈怘嵽CD varchar(13)
    ,曄摦悢検 money
    ,曄摦嬥妟 money
)
AS
/*佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁
//  娭悢柤丂 : fn_GetGetsudoHanni
//  斉悢丂丂 : 001
//  婡擻奣梫 : 懳徾斖埻撪偺嵼屔曄摦傪庢摼
//  堷悢丂丂 : @intKigyouCd int           : 婇嬈CD
//  丂丂丂丂 : @intTenpoCd int            : 揦曑CD
//  丂丂丂丂 : @intBumonCd int            : 晹栧CD
//  丂丂丂丂 : @vcrDateFrom varchar(10)   : 懳徾斖埻FROM
//  丂丂丂丂 : @vcrDateTo varchar(10)     : 懳徾斖埻TO
//  丂丂丂丂 : @vcrSyokuzaiCd varchar(13) : 婇嬈怘嵽CD
//  栠傝抣丂 : 婇嬈怘嵽CD varchar(13)
//  丂丂丂丂 : 曄摦悢検 money
//  丂丂丂丂 : 曄摦嬥妟 money
//  旛峫丂丂 :
//  峏怴棜楌 : 2002/03/14 Rev 1.0.0 by 揷戙
//  峏怴棜楌 : Rev 13.8.24 傾僀價乕懳墳(惗嶻擖屔捛壛丄宱旓壢栚彍偔)  by 搚堜
//  峏怴棜楌 : Rev 14.5.19 婇嬈CD偑傋偨偱彂偐傟偰偄偨僶僌廋惓  by 嶳懞
//佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁佁*/
BEGIN
    INSERT INTO @GetZaikoHendou (
         婇嬈怘嵽CD
        ,曄摦悢検
        ,曄摦嬥妟
    ) SELECT
         G_嵼屔F.婇嬈怘嵽CD
        ,ISNULL(S_巇擖揱昜F.巇擖擖屔悢,0)
        + ISNULL(G_怳懼F_怳懼愭.怳懼悢検,0)
        + ISNULL(G_惗嶻擖屔F.擖屔悢検,0)	--Rev 13.8.24 add
        - ISNULL(G_怳懼F_怳懼尦.怳懼悢検,0)
        - ISNULL(G_弌屔F.弌屔悢検,0)
        - ISNULL(G_怘嵽攑婞F.攑婞悢検,0)
        ,ISNULL(S_巇擖揱昜F.巇擖擖屔嬥妟,0)
        + ISNULL(G_怳懼F_怳懼愭.怳懼嬥妟,0)
        + ISNULL(G_惗嶻擖屔F.擖屔嬥妟,0)	--Rev 13.8.24 add
        - ISNULL(G_怳懼F_怳懼尦.怳懼嬥妟,0)
        - ISNULL(G_弌屔F.弌屔嬥妟,0)
        - ISNULL(G_怘嵽攑婞F.攑婞嬥妟,0)
    FROM (((((
        SELECT
            婇嬈怘嵽CD
        FROM
            G_嵼屔F
        WHERE
            婇嬈CD = @intKigyouCd
            AND 揦曑CD = @intTenpoCd
            AND 晹栧CD = @intBumonCd    
            AND (@vcrSyokuzaiCd = '' OR 婇嬈怘嵽CD = @vcrSyokuzaiCd)
        ) AS G_嵼屔F LEFT JOIN (
    
            SELECT
                 S_巇擖揱昜MF.婇嬈怘嵽CD
                ,ISNULL(SUM(CASE
                    WHEN S_巇擖揱昜HF.揱昜嬫暘 = 1 THEN -S_巇擖揱昜MF.巇擖悢検
                    ELSE S_巇擖揱昜MF.巇擖悢検
                END),0) AS 巇擖擖屔悢
                ,ISNULL(SUM(CASE
                    WHEN S_巇擖揱昜HF.揱昜嬫暘 = 1 THEN -S_巇擖揱昜MF.揦曑巇擖嬥妟
                    ELSE S_巇擖揱昜MF.揦曑巇擖嬥妟
                END),0)  AS 巇擖擖屔嬥妟
            FROM
                S_巇擖揱昜HF 
		INNER JOIN S_巇擖揱昜MF
                	ON (S_巇擖揱昜HF.婇嬈CD = S_巇擖揱昜MF.婇嬈CD
                	AND S_巇擖揱昜HF.婇嬈揱昜斣崋 = S_巇擖揱昜MF.婇嬈揱昜斣崋)
		--Rev 13.8.25 add
		INNER JOIN M_嵼屔狠嫩百 
			ON (S_巇擖揱昜HF.婇嬈CD = M_嵼屔狠嫩百.婇嬈CD)
            WHERE 
                S_巇擖揱昜HF.婇嬈CD = @intKigyouCd 
                AND S_巇擖揱昜HF.揦曑CD = @intTenpoCd 
                AND S_巇擖揱昜HF.晹栧CD = @intBumonCd
                AND S_巇擖揱昜HF.惛嶼巇擖擔 BETWEEN @vcrDateFrom AND @vcrDateTo
                AND (@vcrSyokuzaiCd = '' OR S_巇擖揱昜MF.婇嬈怘嵽CD = @vcrSyokuzaiCd)
		--Rev 13.8.25 add
		AND ((M_嵼屔狠嫩百.宱旓壢栚嵼屔寁忋嬫暘 = 0 AND S_巇擖揱昜HF.壢栚CD IN (SELECT 壢栚CD FROM M_壢栚 WHERE 婇嬈CD = @intKigyouCd AND 宱旓嬫暘 <> 1))
			OR (M_嵼屔狠嫩百.宱旓壢栚嵼屔寁忋嬫暘 = 1))
            GROUP BY
                 S_巇擖揱昜MF.婇嬈怘嵽CD
                
        ) AS S_巇擖揱昜F
        ON G_嵼屔F.婇嬈怘嵽CD = S_巇擖揱昜F.婇嬈怘嵽CD)
    
        LEFT JOIN (
    
            SELECT 
                 婇嬈怘嵽CD
                ,SUM(怳懼悢検) AS 怳懼悢検
                ,SUM(怳懼嬥妟) AS 怳懼嬥妟
            FROM
                G_怳懼F
		--Rev 13.8.25 add
		INNER JOIN M_嵼屔狠嫩百 
			ON (G_怳懼F.婇嬈CD = M_嵼屔狠嫩百.婇嬈CD)
            WHERE 
                G_怳懼F.婇嬈CD = @intKigyouCd 
                AND 怳懼愭揦曑CD = @intTenpoCd 
                AND 怳懼愭晹栧CD = @intBumonCd
                AND 怳懼擔 BETWEEN @vcrDateFrom AND @vcrDateTo
                AND (@vcrSyokuzaiCd = '' OR 婇嬈怘嵽CD = @vcrSyokuzaiCd)
		--Rev 13.8.25 add
		AND ((M_嵼屔狠嫩百.宱旓壢栚嵼屔寁忋嬫暘 = 0 AND G_怳懼F.壢栚CD IN (SELECT 壢栚CD FROM M_壢栚 WHERE 婇嬈CD = @intKigyouCd AND 宱旓嬫暘 <> 1))
			OR (M_嵼屔狠嫩百.宱旓壢栚嵼屔寁忋嬫暘 = 1))
            GROUP BY
                婇嬈怘嵽CD
                
        ) AS G_怳懼F_怳懼愭
        ON G_嵼屔F.婇嬈怘嵽CD = G_怳懼F_怳懼愭.婇嬈怘嵽CD)
    
        LEFT JOIN (
    
            SELECT 
                 婇嬈怘嵽CD
                ,SUM(怳懼悢検) AS 怳懼悢検
                ,SUM(怳懼嬥妟) AS 怳懼嬥妟
            FROM
                G_怳懼F
		--Rev 13.8.25 add
		INNER JOIN M_嵼屔狠嫩百 
			ON (G_怳懼F.婇嬈CD = M_嵼屔狠嫩百.婇嬈CD)
            WHERE 
                G_怳懼F.婇嬈CD = @intKigyouCd 
                AND 怳懼尦揦曑CD = @intTenpoCd 
                AND 怳懼尦晹栧CD = @intBumonCd
                AND 怳懼擔 BETWEEN @vcrDateFrom AND @vcrDateTo
                AND (@vcrSyokuzaiCd = '' OR 婇嬈怘嵽CD = @vcrSyokuzaiCd)
		--Rev 13.8.25 add
		AND ((M_嵼屔狠嫩百.宱旓壢栚嵼屔寁忋嬫暘 = 0 AND G_怳懼F.壢栚CD IN (SELECT 壢栚CD FROM M_壢栚 WHERE 婇嬈CD = @intKigyouCd AND 宱旓嬫暘 <> 1))
			OR (M_嵼屔狠嫩百.宱旓壢栚嵼屔寁忋嬫暘 = 1))
            GROUP BY
                婇嬈怘嵽CD
                
        ) AS G_怳懼F_怳懼尦
        ON G_嵼屔F.婇嬈怘嵽CD = G_怳懼F_怳懼尦.婇嬈怘嵽CD)
    
        LEFT JOIN (
    
            SELECT 
                 婇嬈怘嵽CD
                ,SUM(弌屔悢検) AS 弌屔悢検
                ,SUM(弌屔嬥妟) AS 弌屔嬥妟
            FROM
                G_弌屔F
            WHERE 
                婇嬈CD = @intKigyouCd 
                AND 揦曑CD = @intTenpoCd 
                AND 晹栧CD = @intBumonCd
                AND 弌屔擔 BETWEEN @vcrDateFrom AND @vcrDateTo
                AND (@vcrSyokuzaiCd = '' OR 婇嬈怘嵽CD = @vcrSyokuzaiCd)
            GROUP BY
                婇嬈怘嵽CD
                
        ) AS G_弌屔F
        ON G_嵼屔F.婇嬈怘嵽CD = G_弌屔F.婇嬈怘嵽CD)
    
        LEFT JOIN (
    
            SELECT 
                 婇嬈怘嵽CD
                ,SUM(攑婞悢検) AS 攑婞悢検
                ,SUM(攑婞嬥妟) AS 攑婞嬥妟
            FROM
                G_怘嵽攑婞F
            WHERE 
                婇嬈CD = @intKigyouCd 
                AND 揦曑CD = @intTenpoCd 
                AND 晹栧CD = @intBumonCd
                AND 攑婞擔 BETWEEN @vcrDateFrom AND @vcrDateTo
                AND (@vcrSyokuzaiCd = '' OR 婇嬈怘嵽CD = @vcrSyokuzaiCd)
            GROUP BY
                婇嬈怘嵽CD
                
        ) AS G_怘嵽攑婞F
        ON G_嵼屔F.婇嬈怘嵽CD = G_怘嵽攑婞F.婇嬈怘嵽CD
    
    --Rev 13.8.24 add
        LEFT JOIN (
    
            SELECT 
                 婇嬈怘嵽CD
                ,SUM(擖屔悢検) AS 擖屔悢検
                ,SUM(擖屔嬥妟) AS 擖屔嬥妟
            FROM
                G_惗嶻擖屔F
            WHERE 
                婇嬈CD = @intKigyouCd 
                AND 揦曑CD = @intTenpoCd 
                AND 晹栧CD = @intBumonCd
                AND 惗嶻擔 BETWEEN @vcrDateFrom AND @vcrDateTo
                AND (@vcrSyokuzaiCd = '' OR 婇嬈怘嵽CD = @vcrSyokuzaiCd)
            GROUP BY
                婇嬈怘嵽CD
                
        ) AS G_惗嶻擖屔F
        ON G_嵼屔F.婇嬈怘嵽CD = G_惗嶻擖屔F.婇嬈怘嵽CD
    --Rev 13.8.24 add end

    RETURN
END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

