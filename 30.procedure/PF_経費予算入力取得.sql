if exists (select * from dbo.sysobjects where id = object_id(N'[PF_経費予算入力取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PF_経費予算入力取得
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PF_経費予算入力取得
     @intKigyouCd int            --企業CD
    ,@intTenpoCd int             --店舗CD
    ,@vcrNengetsu varchar(7)     --年月
    ,@intKeihiKbn int            --経費区分
-- add sta Rev 11.5.6 by y.ikematsu
    ,@intInputPtn int            --入力条件
    ,@intCopyPtn  int            --複写条件
	,@vcrGetudoSta varchar(10)    --月度開始日
    ,@vcrGetudoEnd varchar(10)    --月度終了日
	,@vcrKisyuSta varchar(10)     --期首日
    ,@vcrKisyuEnd varchar(10)     --期終日
    ,@vcrCopyGetuSta varchar(7)   --複写先(FROM)
    ,@vcrCopyGetuEnd varchar(7)   --複写先(TO)
-- add end Rev 11.5.6 by y.ikematsu

AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: PF_経費予算入力取得
//  版数　　: 001
//  機能概要: 経費予算入力用データ取得
//  引数　　: @intKigyouCd int             企業CD
//  　　　　: @intTenpoCd int              店舗CD
//  　　　　: @vcrNengetsu varchar(7)      年月
//  　　　　: @intKeihiKbn in              経費区分
//          : @intInputPtn int             複写条件
//          : @intCopyPtn  int             入力条件 
//	        : @vcrGetudoSta varchar(10)    月度開始日
//          : @vcrGetudoEnd varchar(10)    月度終了日
//	        : @vcrKisyuSta varchar(10)     期首日
//          : @vcrKisyuEnd varchar(10)     期終日
//          : @vcrCopyGetuSta varchar(7)   複写先(FROM)
//          : @vcrCopyGetuEnd varchar(7)   複写先(TO)
//  戻り値　:
//  備考　　:
//  更新履歴: 2002/04/10    Rev 1.0.0 by 田代
//  更新履歴: 2011/05/10    Rev 11.5.6 by 池松
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

SELECT
	 M_科目.科目CD
	,M_科目.科目名称
    ,ISNULL(M_集計科目.科目CD,0) AS 集計科目CD
	,ISNULL(M_集計科目.科目名称,'') AS 集計科目名称
    ,
    CASE WHEN @intInputPtn = 1 THEN
        ISNULL(F_経費予算F.予算金額,
        CASE
            WHEN M_科目.予算区分 = 1 THEN 
                ISNULL(直近予算.予算金額,0)
            WHEN M_科目.予算区分 = 2 THEN
                ISNULL(ROUND(A_月別売上予算F.金額 * M_科目.利率 / 100,0),0)
-- add sta Rev 11.5.6 by y.ikematsu
	    WHEN M_科目.予算区分 = 3 THEN
			CASE WHEN
			   CASE WHEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.パターン差分, M_経費支援地区.パターン差分), M_経費支援企業.パターン差分), NULL) = 0 
			   THEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.平均, M_経費支援地区.平均), M_経費支援企業.平均), 0)
		           ELSE
		           0
		           END = 3
		        THEN ISNULL(WK_前年同月月末.実績金額,0)
		        WHEN 
			   CASE WHEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.パターン差分, M_経費支援地区.パターン差分), M_経費支援企業.パターン差分), NULL) = 0 
			   THEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.平均, M_経費支援地区.平均), M_経費支援企業.平均), 0)
		           ELSE
		           0
		           END = 4
	            THEN
			   CASE WHEN WK_データ存在月数.データ存在月数 = 0 or WK_データ存在月数.データ存在月数 IS NULL
			   THEN ISNULL(WK_過去12ヶ月合計.過去12ヶ月合計,0)
			   ELSE ROUND(WK_過去12ヶ月合計.過去12ヶ月合計 / WK_データ存在月数.データ存在月数, 0)
			   END
			ELSE 0
			END
	    ELSE 0
	    END)
    WHEN @intInputPtn = 2 
    THEN 
        CASE WHEN @intCopyPtn = 1 THEN
            ISNULL(WK_経費予算.予算金額,0)
        ELSE
            ISNULL(WK_経費予算_範囲.予算金額,0)
        END
	ELSE 0
	END
-- add end Rev 11.5.6 by y.ikematsu
    AS 予算金額
    ,CASE
        WHEN F_経費予算F.予算金額 IS NULL THEN 1
        ELSE 0
    END AS 処理区分,
-- add sta Rev 11.5.6 by y.ikematsu
    CASE WHEN
        CASE WHEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.パターン差分, M_経費支援地区.パターン差分), M_経費支援企業.パターン差分), NULL) = 0 
        THEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.平均, M_経費支援地区.平均), M_経費支援企業.平均), 0)
        ELSE
        0
        END = 3
    THEN
        ISNULL(WK_前年同月月末.実績金額,0)
    ELSE
        0
    END  AS 前年同月実績,
    
    CASE WHEN
        CASE WHEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.パターン差分, M_経費支援地区.パターン差分), M_経費支援企業.パターン差分), NULL) = 0 
        THEN ISNULL(ISNULL(ISNULL(M_経費支援店舗.平均, M_経費支援地区.平均), M_経費支援企業.平均), 0)
        ELSE
        0
        END = 4
    THEN
        CASE WHEN WK_データ存在月数.データ存在月数 = 0 or WK_データ存在月数.データ存在月数 IS NULL
        THEN ISNULL(WK_過去12ヶ月合計.過去12ヶ月合計,0)
        ELSE ROUND(WK_過去12ヶ月合計.過去12ヶ月合計 / WK_データ存在月数.データ存在月数, 0)
        END
    ELSE 0
    END AS 過去12ヶ月合計,
    CASE WHEN  @intInputPtn = 2  
    THEN 
    	CASE WHEN @intCopyPtn = 1 THEN  ISNULL(WK_経費予算.年月,'0') 
    	ELSE ISNULL(WK_経費予算_範囲.年月,'0')
    	END
    ELSE '0'
    END AS 年月,
    CASE WHEN F_経費予算F.予算金額 IS NULL THEN 0 ELSE 1 END AS 経費予算存在ﾌﾗｸﾞ
-- add end Rev 11.5.6 by y.ikematsu
FROM
    M_科目 LEFT JOIN M_科目 AS M_集計科目
    ON (M_科目.企業CD = M_集計科目.企業CD
    AND M_科目.集計科目CD = M_集計科目.科目CD)
    LEFT JOIN F_経費予算F
    ON (M_科目.企業CD = F_経費予算F.企業CD
    AND M_科目.科目CD = F_経費予算F.科目CD
    AND F_経費予算F.年月 = @vcrNengetsu
    AND F_経費予算F.店舗CD = @intTenpoCd)
    LEFT JOIN (
        SELECT
             F_経費予算F.企業CD,F_経費予算F.店舗CD
            ,F_経費予算F.科目CD,F_経費予算F.予算金額
        FROM
            F_経費予算F INNER JOIN (
            SELECT
                企業CD,店舗CD,科目CD,MAX(年月) AS 年月
            FROM
                F_経費予算F
            WHERE
                年月 < @vcrNengetsu
            GROUP BY
                企業CD,店舗CD,科目CD
            ) 直近予算年月
            ON (直近予算年月.企業CD = F_経費予算F.企業CD
            AND 直近予算年月.店舗CD = F_経費予算F.店舗CD
            AND 直近予算年月.科目CD = F_経費予算F.科目CD
            AND 直近予算年月.年月 = F_経費予算F.年月)
        WHERE
            F_経費予算F.企業CD = @intKigyouCd
            AND F_経費予算F.店舗CD = @intTenpoCd
    ) 直近予算
    ON (M_科目.科目CD = 直近予算.科目CD
    AND M_科目.予算区分 = 1)
    LEFT JOIN A_月別売上予算F
    ON (A_月別売上予算F.企業CD = @intKigyouCd
    AND M_科目.予算区分 = 2
    AND A_月別売上予算F.店舗CD = @intTenpoCd
    AND A_月別売上予算F.売上年月 = @vcrNengetsu)
-- add sta Rev 11.5.6 by y.ikematsu
LEFT JOIN(	
		SELECT SUM(ABS(入力支援パターン - WK_退避.平均)) AS パターン差分, WK_退避.平均 as 平均, M_経費実績入力支援.企業CD, M_経費実績入力支援.科目CD FROM M_経費実績入力支援
		LEFT JOIN  
			(SELECT AVG(入力支援パターン) AS 平均, 企業CD, 科目CD  FROM M_経費実績入力支援
			 WHERE     企業CD =  @intKigyouCd  
			 AND   地区CD = (SELECT 地区CD FROM M_店舗 WHERE 企業CD = @intKigyouCd and 店舗CD = @intTenpoCd) 
			 AND   店舗CD = 0 
			 GROUP BY  企業CD, 科目CD
			 ) WK_退避
			 ON WK_退避.企業CD = M_経費実績入力支援.企業CD 
			 AND WK_退避.科目CD = M_経費実績入力支援.科目CD
		WHERE M_経費実績入力支援.企業CD = @intKigyouCd
		AND   M_経費実績入力支援.地区CD = (SELECT 地区CD FROM M_店舗 WHERE 企業CD = @intKigyouCd and 店舗CD = @intTenpoCd)
		AND   M_経費実績入力支援.店舗CD = 0 
		GROUP BY M_経費実績入力支援.企業CD,M_経費実績入力支援.科目CD,WK_退避.平均
		) AS M_経費支援地区
		ON  M_科目.企業CD = M_経費支援地区.企業CD
		AND M_科目.科目CD = M_経費支援地区.科目CD

	LEFT JOIN ( 
		SELECT SUM(ABS(入力支援パターン - WK_退避.平均)) AS パターン差分, WK_退避.平均 as 平均, M_経費実績入力支援.企業CD, M_経費実績入力支援.科目CD FROM M_経費実績入力支援
		LEFT JOIN  
			(SELECT AVG(入力支援パターン) AS 平均, 企業CD, 科目CD  FROM M_経費実績入力支援
			 WHERE     企業CD =  @intKigyouCd  
			 AND   地区CD = 0
			 AND   店舗CD = 0 
			 GROUP BY  企業CD, 科目CD
			 ) WK_退避
			 ON WK_退避.企業CD = M_経費実績入力支援.企業CD 
			 AND WK_退避.科目CD = M_経費実績入力支援.科目CD
		WHERE M_経費実績入力支援.企業CD = @intKigyouCd
		AND   M_経費実績入力支援.地区CD = 0 
		AND   M_経費実績入力支援.店舗CD = 0 
		GROUP BY M_経費実績入力支援.企業CD,M_経費実績入力支援.科目CD,WK_退避.平均
		) AS M_経費支援企業 
		ON  M_科目.企業CD = M_経費支援企業.企業CD 
		AND M_科目.科目CD = M_経費支援企業.科目CD 	
	LEFT JOIN ( 
		SELECT SUM(ABS(入力支援パターン - WK_退避.平均)) AS パターン差分, WK_退避.平均 as 平均, M_経費実績入力支援.企業CD, M_経費実績入力支援.科目CD FROM M_経費実績入力支援
		LEFT JOIN  
			(SELECT AVG(入力支援パターン) AS 平均, 企業CD, 科目CD  FROM M_経費実績入力支援
			 WHERE 企業CD =  @intKigyouCd  
			 AND   地区CD = 0
			 AND   店舗CD = @intTenpoCd 
			 GROUP BY  企業CD, 科目CD
			 ) WK_退避
			 ON WK_退避.企業CD = M_経費実績入力支援.企業CD 
			 AND WK_退避.科目CD = M_経費実績入力支援.科目CD
		WHERE M_経費実績入力支援.企業CD = @intKigyouCd
		AND   M_経費実績入力支援.地区CD = 0
		AND   M_経費実績入力支援.店舗CD = @intTenpoCd
		GROUP BY M_経費実績入力支援.企業CD,M_経費実績入力支援.科目CD,WK_退避.平均
		) AS M_経費支援店舗 
		ON  M_科目.企業CD = M_経費支援店舗.企業CD 
		AND M_科目.科目CD = M_経費支援店舗.科目CD 
        
	LEFT JOIN ( 
		SELECT SUM(実績金額) AS 実績金額,企業CD,店舗CD,科目CD 
		FROM F_経費実績F 
		WHERE 年月日 BETWEEN @vcrGetudoSta AND @vcrGetudoEnd
		GROUP BY 企業CD,店舗CD,科目CD
		) AS WK_前年同月月末 
		ON  M_科目.企業CD = WK_前年同月月末.企業CD 
		AND M_科目.科目CD = WK_前年同月月末.科目CD 
		AND WK_前年同月月末.店舗CD = @intTenpoCd
	LEFT JOIN ( 
		SELECT SUM(実績金額) AS 過去12ヶ月合計,企業CD,店舗CD,科目CD
		 FROM F_経費実績F 
		WHERE 年月日 BETWEEN @vcrKisyuSta AND @vcrKisyuEnd
		GROUP BY 企業CD,店舗CD,科目CD
		) AS WK_過去12ヶ月合計
		ON  M_科目.企業CD = WK_過去12ヶ月合計.企業CD 
		AND M_科目.科目CD = WK_過去12ヶ月合計.科目CD 
		AND WK_過去12ヶ月合計.店舗CD = @intTenpoCd
	LEFT JOIN ( 
		SELECT COUNT(*) AS データ存在月数,企業CD,科目CD,店舗CD 
		FROM 
		 (SELECT 企業CD,科目CD,店舗CD,COUNT(年月日) AS データ件数 
		FROM F_経費実績F 
		WHERE 年月日 BETWEEN @vcrKisyuSta AND @vcrKisyuEnd
		GROUP BY SUBSTRING(CONVERT(VARCHAR, 年月日, 111), 1, 7),企業CD,店舗CD,科目CD
		) AS WK_件数 
		GROUP BY 企業CD,店舗CD,科目CD
		) AS WK_データ存在月数 
		ON M_科目.企業CD = WK_データ存在月数.企業CD 
		AND M_科目.科目CD = WK_データ存在月数.科目CD 
		AND WK_データ存在月数.店舗CD = @intTenpoCd
	LEFT JOIN (
		SELECT 予算金額, 企業CD, 店舗CD, 科目CD,年月
		FROM F_経費予算F
		WHERE 年月 = @vcrNengetsu
		) AS WK_経費予算
		ON M_科目.企業CD = WK_経費予算.企業CD 
		AND M_科目.科目CD = WK_経費予算.科目CD 
		AND WK_経費予算.店舗CD = @intTenpoCd
	LEFT JOIN (
		SELECT 予算金額, 企業CD, 店舗CD, 科目CD,年月
		FROM F_経費予算F
		WHERE 年月 BETWEEN @vcrCopyGetuSta AND @vcrCopyGetuEnd
		) AS WK_経費予算_範囲
		ON M_科目.企業CD = WK_経費予算_範囲.企業CD 
		AND M_科目.科目CD = WK_経費予算_範囲.科目CD 
		AND WK_経費予算_範囲.店舗CD = @intTenpoCd
-- add end Rev 11.5.6 by y.ikematsu
WHERE
	M_科目.企業CD = @intKigyouCd
    AND M_科目.集計区分 = 0 
    AND M_科目.経費区分 = @intKeihiKbn
ORDER BY
     ISNULL(M_集計科目.行番号,M_科目.行番号),ISNULL(M_集計科目.科目CD,M_科目.科目CD)
    ,M_科目.行番号,M_科目.科目CD

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

