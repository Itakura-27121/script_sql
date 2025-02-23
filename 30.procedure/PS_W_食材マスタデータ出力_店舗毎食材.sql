if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_W_食材マスタデータ出力_店舗毎食材]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
    drop procedure [dbo].[PS_W_食材マスタデータ出力_店舗毎食材]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE PS_W_食材マスタデータ出力_店舗毎食材
     @numPatternCode            numeric(5,0)
    ,@varCreateDateTime         nvarchar(19)
    ,@varAspitId                nvarchar(60)
    ,@varNengappi               nvarchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PS_W_食材マスタデータ出力_店舗毎食材]
 *  機能概要    : 指定の店舗先の食材を抽出し、WM_業態OB食材マスタデータ出力 に登録
 *  引数        : @numPatternCode           : パターンCD
 *              : @varCreateDateTime        : 作成日時
 *              : @varAspitId               : AspitID
 *              : @varNengappi              : 年月日
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : 
 *  更新履歴    : Rev 23.11.28  V2A9-720 献立ソフト連携用データの出力仕様変更対応（s-1233）・新規作成 by 森口
 ************************************************************************/
    
    -- 事前削除
    DELETE FROM [WM_業態OB食材マスタデータ出力]
     WHERE [作成日時] = @varCreateDateTime
       AND [AspitID] = @varAspitId
       AND [パターンCD] = @numPatternCode

    -- WM_業態OB食材マスタデータ出力 に登録
    INSERT INTO [WM_業態OB食材マスタデータ出力]
    (
         [作成日時]
        ,[AspitID]
        ,[パターンCD]
        ,[業者CD]
        ,[業者食材CD]
        ,[企業CD]
        ,[業態CD]
        ,[発注分類CD]
        ,[業態最小店舗CD]
        ,[企業食材CD]
        ,[業者食材名称]
        ,[業者食材ｶﾅ名称]
        ,[企業食材名称]
        ,[企業食材ｶﾅ名称]
        ,[規格]
        ,[規格ｶﾅ名称]
        ,[大分類CD]
        ,[中分類CD]
        ,[取扱開始日]
        ,[取扱終了日]
        ,[業者新単価開始日]
        ,[業者本部旧売価]
        ,[業者本部新売価]
        ,[業者店舗旧売価]
        ,[業者店舗新売価]
        ,[業者前回新単価開始日]
        ,[業者前回本部旧売価]
        ,[業者前回本部新売価]
        ,[業者前回店舗旧売価]
        ,[業者前回店舗新売価]
        ,[業者店舗旧単価適用区分]
        ,[業者店舗新単価適用区分]
        ,[新単価開始日]
        ,[本部旧売価]
        ,[本部新売価]
        ,[店舗旧売価]
        ,[店舗新売価]
        ,[店舗旧単価適用区分]
        ,[店舗新単価適用区分]
        ,[前回新単価開始日]
        ,[前回本部旧売価]
        ,[前回本部新売価]
        ,[前回店舗旧売価]
        ,[前回店舗新売価]
        ,[単価単位]
        ,[発注入数]
        ,[発注単位]
        ,[消費税区分]
        ,[発注区分]
        ,[物流区分]
        ,[新二次店開始日]
        ,[二次店仕入先CD]
        ,[新二次店仕入先CD]
        ,[業者単価単位]
        ,[業者発注入数]
        ,[業者発注単位]
        ,[業者消費税区分]
        ,[業者発注区分]
        ,[業者物流区分]
        ,[業者新二次店開始日]
        ,[業者二次店仕入先CD]
        ,[業者新二次店仕入先CD]
        ,[諸口区分]
        ,[業者相場品区分]
        ,[相場品区分]
        ,[配送ﾊﾟﾀｰﾝCD]
        ,[商品情報管理区分]
        ,[企業更新ﾌﾗｸﾞ]
        ,[業者取扱開始日]
        ,[業者取扱終了日]
        ,[小数発注]
        ,[業者小数発注]
        ,[備考]
        ,[業者備考]
        ,[温度帯]
        ,[現店舗発注単価]
        ,[現本部発注単価]
        ,[更新日付]
    )
    SELECT
         @varCreateDateTime AS 作成日時
        ,@varAspitID AS AspitID
        ,TMP.[パターンCD]
        ,[M_業者企業食材].[業者CD]
        ,[M_業者企業食材].[業者食材CD]
        ,[M_業者企業食材].[企業CD]
        ,0 AS 業態CD
        ,0 AS 発注分類CD
        ,TMP.[店舗CD] AS 業態最小店舗CD
        ,[M_業者企業食材].[企業食材CD]
        ,[M_業者企業食材].[業者食材名称]
        ,[M_業者企業食材].[業者食材ｶﾅ名称]
        ,TMP.[企業食材名称]
        ,TMP.[企業食材ｶﾅ名称]
        ,[M_業者企業食材].[規格]
        ,[M_業者企業食材].[規格ｶﾅ名称]
        ,TMP.[大分類CD]
        ,TMP.[中分類CD]
        ,[M_業者企業食材].[取扱開始日]
        ,[M_業者企業食材].[取扱終了日]
        ,[M_業者企業食材].[業者新単価開始日]
        ,[M_業者企業食材].[業者本部旧売価]
        ,[M_業者企業食材].[業者本部新売価]
        ,[M_業者企業食材].[業者店舗旧売価]
        ,[M_業者企業食材].[業者店舗新売価]
        ,[M_業者企業食材].[業者前回新単価開始日]
        ,[M_業者企業食材].[業者前回本部旧売価]
        ,[M_業者企業食材].[業者前回本部新売価]
        ,[M_業者企業食材].[業者前回店舗旧売価]
        ,[M_業者企業食材].[業者前回店舗新売価]
        ,[M_業者企業食材].[業者店舗旧単価適用区分]
        ,[M_業者企業食材].[業者店舗新単価適用区分] 
        ,[M_業者企業食材].[新単価開始日]
        ,[M_業者企業食材].[本部旧売価]
        ,[M_業者企業食材].[本部新売価]
        ,[M_業者企業食材].[店舗旧売価]
        ,[M_業者企業食材].[店舗新売価]
        ,[M_業者企業食材].[店舗旧単価適用区分]
        ,[M_業者企業食材].[店舗新単価適用区分]
        ,[M_業者企業食材].[前回新単価開始日]
        ,[M_業者企業食材].[前回本部旧売価]
        ,[M_業者企業食材].[前回本部新売価]
        ,[M_業者企業食材].[前回店舗旧売価]
        ,[M_業者企業食材].[前回店舗新売価]
        ,[M_業者企業食材].[単価単位]
        ,[M_業者企業食材].[発注入数]
        ,[M_業者企業食材].[発注単位]
        ,[M_業者企業食材].[消費税区分]
        ,[M_業者企業食材].[発注区分]
        ,[M_業者企業食材].[物流区分]
        ,[M_業者企業食材].[新二次店開始日]
        ,[M_業者企業食材].[二次店仕入先CD]
        ,[M_業者企業食材].[新二次店仕入先CD]
        ,[M_業者企業食材].[業者単価単位]
        ,[M_業者企業食材].[業者発注入数]
        ,[M_業者企業食材].[業者発注単位]
        ,[M_業者企業食材].[業者消費税区分]
        ,[M_業者企業食材].[業者発注区分]
        ,[M_業者企業食材].[業者物流区分]
        ,[M_業者企業食材].[業者新二次店開始日]
        ,[M_業者企業食材].[業者二次店仕入先CD]
        ,[M_業者企業食材].[業者新二次店仕入先CD]
        ,[M_業者企業食材].[諸口区分]
        ,[M_業者企業食材].[業者相場品区分]
        ,[M_業者企業食材].[相場品区分]
        ,[M_業者企業食材].[配送ﾊﾟﾀｰﾝCD]
        ,[M_業者企業食材].[商品情報管理区分]
        ,[M_業者企業食材].[企業更新ﾌﾗｸﾞ]
        ,[M_業者企業食材].[業者取扱開始日]
        ,[M_業者企業食材].[業者取扱終了日]
        ,[M_業者企業食材].[小数発注]
        ,[M_業者企業食材].[業者小数発注]
        ,[M_業者企業食材].[備考]
        ,[M_業者企業食材].[業者備考]
        ,[M_業者企業食材].[温度帯]
        ,0 AS 現店舗発注単価
        ,0 AS 現本部発注単価
        ,Replace(CONVERT(VARCHAR, GETDATE(), 120),'-','/') AS 更新日付
     FROM (
        SELECT
             [M_食材マスタ情報出力パターン].[パターンCD]
            ,[M_企業食材].[企業CD]
            ,店舗仕入単価設定.[店舗CD]
            ,[M_企業食材].[企業食材CD]
            ,[M_企業食材].[企業食材名称]
            ,[M_企業食材].[企業食材ｶﾅ名称]
            ,[M_企業食材].[大分類CD]
            ,[M_企業食材].[中分類CD]
            ,[M_企業食材].[旧食材ID]
            ,[M_企業食材].[新食材ID]
            ,[M_企業食材].[新仕入先開始日]
          FROM [M_企業食材] WITH(NOLOCK)
         INNER JOIN [M_食材マスタ情報出力パターン] WITH(NOLOCK)
            ON [M_食材マスタ情報出力パターン].[企業CD] = [M_企業食材].[企業CD]
         INNER MERGE JOIN  M_店舗仕入単価設定 店舗仕入単価設定 WITH(NOLOCK)
            ON 店舗仕入単価設定.[企業CD] = [M_企業食材].[企業CD]
            AND 店舗仕入単価設定.[店舗CD] <> 0
            AND 店舗仕入単価設定.[企業食材CD] <> ''
            AND 店舗仕入単価設定.[企業食材CD] = [M_企業食材].[企業食材CD]
         WHERE [M_食材マスタ情報出力パターン].[パターンCD] = @numPatternCode
         AND (EXISTS
        (SELECT * FROM [M_食材マスタ情報出力_検索条件_店舗毎] AS 検索条件 WITH(NOLOCK)
        WHERE 検索条件.[パターンCD] = @numPatternCode
        AND 検索条件.[企業CD] = 店舗仕入単価設定.[企業CD]
        AND 検索条件.[店舗CD] = 店舗仕入単価設定.[店舗CD]
        ) OR NOT EXISTS
        (SELECT * FROM [M_食材マスタ情報出力_検索条件_店舗毎] AS 検索条件 WITH(NOLOCK)
        WHERE 検索条件.[パターンCD] = @numPatternCode
        ))
        UNION
        SELECT
             [M_食材マスタ情報出力パターン].[パターンCD]
            ,[M_企業食材].[企業CD]
            ,店舗仕入単価設定.[店舗CD]
            ,[M_企業食材].[企業食材CD]
            ,[M_企業食材].[企業食材名称]
            ,[M_企業食材].[企業食材ｶﾅ名称]
            ,[M_企業食材].[大分類CD]
            ,[M_企業食材].[中分類CD]
            ,[M_企業食材].[旧食材ID]
            ,[M_企業食材].[新食材ID]
            ,[M_企業食材].[新仕入先開始日]
          FROM [M_企業食材] WITH(NOLOCK)
         INNER JOIN [M_食材マスタ情報出力パターン] WITH(NOLOCK)
            ON [M_食材マスタ情報出力パターン].[企業CD] = [M_企業食材].[企業CD]
         INNER MERGE JOIN  M_店舗仕入単価設定 店舗仕入単価設定 WITH(NOLOCK)
            ON 店舗仕入単価設定.[企業CD] = [M_企業食材].[企業CD]
            AND 店舗仕入単価設定.[店舗CD] <> 0
            AND 店舗仕入単価設定.[企業食材CD] = ''
         WHERE [M_食材マスタ情報出力パターン].[パターンCD] = @numPatternCode
         AND (EXISTS
        (SELECT * FROM [M_食材マスタ情報出力_検索条件_店舗毎] AS 検索条件 WITH(NOLOCK)
        WHERE 検索条件.[パターンCD] = @numPatternCode
        AND 検索条件.[企業CD] = 店舗仕入単価設定.[企業CD]
        AND 検索条件.[店舗CD] = 店舗仕入単価設定.[店舗CD]
        ) OR NOT EXISTS
        (SELECT * FROM [M_食材マスタ情報出力_検索条件_店舗毎] AS 検索条件 WITH(NOLOCK)
        WHERE 検索条件.[パターンCD] = @numPatternCode
        ))
    ) AS TMP
    INNER JOIN [M_店舗] WITH(NOLOCK)
        ON [M_店舗].[企業CD] = TMP.[企業CD]
        AND [M_店舗].[店舗CD] = TMP.[店舗CD]
    --部門件数取得（オーダーブック絞り込みの条件判定に利用）
    LEFT JOIN
         (SELECT 企業CD, 店舗CD, COUNT(*) 部門数
            FROM M_部門 WITH(NOLOCK)
           WHERE 終了日付 >= CONVERT(VARCHAR, @varNengappi, 111)
           GROUP BY 企業CD, 店舗CD
         ) M_部門
      ON M_部門.企業CD = TMP.[企業CD]
     AND M_部門.店舗CD = TMP.[店舗CD]
    LEFT JOIN [M_食材店舗単価] WITH(NOLOCK)
		ON [M_食材店舗単価].[企業CD] = [M_店舗].[企業CD]
		AND [M_食材店舗単価].[店舗CD] = [M_店舗].[店舗CD]
		AND [M_食材店舗単価].[企業食材CD] = TMP.[企業食材CD]
    LEFT JOIN [M_食材地区単価] WITH(NOLOCK)
		ON [M_食材地区単価].[企業CD] = [M_店舗].[企業CD]
		AND [M_食材地区単価].[企業食材CD] = TMP.[企業食材CD]
		AND [M_食材地区単価].[地区CD] = [M_店舗].[地区CD]
    INNER JOIN [M_業者企業食材] WITH(NOLOCK)
		ON [M_業者企業食材].[食材ID]
		= CASE WHEN ISNULL([M_食材店舗単価].[新仕入先開始日], ISNULL([M_食材地区単価].[新仕入先開始日], TMP.[新仕入先開始日])) <= CONVERT(VARCHAR, @varNengappi, 111)
			THEN ISNULL([M_食材店舗単価].[新食材ID], ISNULL([M_食材地区単価].[新食材ID], TMP.[新食材ID]))
			ELSE ISNULL([M_食材店舗単価].[旧食材ID], ISNULL([M_食材地区単価].[旧食材ID], TMP.[旧食材ID]))
			END
        AND [M_業者企業食材].[取扱開始日] <= CONVERT(VARCHAR, @varNengappi, 111)
        AND [M_業者企業食材].[取扱終了日] >= CONVERT(VARCHAR, @varNengappi, 111)
    LEFT JOIN M_店舗別食材終了日設定 WITH(NOLOCK)
        ON [M_店舗別食材終了日設定].[企業CD] = TMP.[企業CD]
        AND [M_店舗別食材終了日設定].[店舗CD] = TMP.[店舗CD]
        AND [M_店舗別食材終了日設定].[企業食材CD] = TMP.[企業食材CD]
    LEFT JOIN M_業態別食材終了日設定 WITH(NOLOCK)
        ON [M_業態別食材終了日設定].[企業CD] = TMP.[企業CD]
        AND [M_業態別食材終了日設定].[業態CD] = [M_店舗].[業態CD]
        AND [M_業態別食材終了日設定].[企業食材CD] = TMP.[企業食材CD]
     WHERE
     -- ▼▼▼ オーダーブック関連の絞り込み ▼▼▼
     (   --オーフダーブック仕入先設定が存在しない仕入先はオーダーブック食材による絞り込みを行わない
         (NOT EXISTS
               (SELECT *
                  FROM [M_発注分類選択] WITH(NOLOCK)
                  LEFT JOIN
                       [M_発注分類] WITH(NOLOCK)
                    ON [M_発注分類].[企業CD] = [M_発注分類選択].[企業CD]
                   AND [M_発注分類].[店舗CD] = [M_発注分類選択].[店舗CD]
                   AND [M_発注分類].[発注分類CD] = [M_発注分類選択].[発注分類CD]
                   AND [M_発注分類].[使用開始日] <= CONVERT(VARCHAR, @varNengappi, 111)
                   AND [M_発注分類].[使用終了日] >= CONVERT(VARCHAR, @varNengappi, 111)
                   AND [M_発注分類].[使用区分] IN (0, 1)
                   AND [M_発注分類選択].[業店判断ﾌﾗｸﾞ] = 1
                  LEFT JOIN
                       [M_業態発注分類] WITH(NOLOCK)
                    ON [M_業態発注分類].[企業CD] = [M_発注分類選択].[企業CD]
                   AND [M_業態発注分類].[業態CD] = [M_店舗].[業態CD]
                   AND [M_業態発注分類].[発注分類CD] = [M_発注分類選択].[発注分類CD]
                   AND [M_業態発注分類].[使用開始日] <= CONVERT(VARCHAR, @varNengappi, 111)
                   AND [M_業態発注分類].[使用終了日] >= CONVERT(VARCHAR, @varNengappi, 111)
                   AND [M_業態発注分類].[使用区分] IN (0, 1)
                   AND [M_発注分類選択].[業店判断ﾌﾗｸﾞ] = 0
                 WHERE [M_発注分類選択].[企業CD] = TMP.[企業CD]
                   AND [M_発注分類選択].[店舗CD] = TMP.[店舗CD]
                   AND [M_発注分類選択].[仕入先CD] = [M_業者企業食材].[業者CD]
                   AND ([M_発注分類].[企業CD] Is Not Null OR [M_業態発注分類].[企業CD] Is Not Null)
               )
         )
      OR --オーダーブック食材による絞り込み
         (   EXISTS
                (SELECT *
                   FROM [M_発注分類] WITH(NOLOCK)
                   LEFT JOIN
                        [M_ｵｰﾀﾞﾌﾞｯｸ] WITH(NOLOCK)
                     ON [M_ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = [M_発注分類].[企業CD]
                    AND [M_ｵｰﾀﾞﾌﾞｯｸ].[店舗CD] = [M_発注分類].[店舗CD]
                    AND [M_ｵｰﾀﾞﾌﾞｯｸ].[発注分類CD] = [M_発注分類].[発注分類CD]
                   LEFT JOIN
                        [M_発注分類選択] WITH(NOLOCK)
                     ON [M_発注分類選択].[企業CD] = [M_発注分類].[企業CD]
                    AND [M_発注分類選択].[店舗CD] = [M_発注分類].[店舗CD]
                    AND [M_発注分類選択].[仕入先CD] = [M_業者企業食材].[業者CD]
                    AND [M_発注分類選択].[発注分類CD] = [M_発注分類].[発注分類CD]
                    AND [M_発注分類選択].[業店判断ﾌﾗｸﾞ] = 1
                  WHERE [M_発注分類].[企業CD] = TMP.[企業CD]
                    AND [M_発注分類].[店舗CD] = TMP.[店舗CD]
                    AND [M_発注分類].[使用開始日] <= CONVERT(VARCHAR, @varNengappi, 111)
                    AND [M_発注分類].[使用終了日] >= CONVERT(VARCHAR, @varNengappi, 111)
                    AND [M_発注分類].[使用区分] IN (0, 1)
                    AND [M_ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = TMP.[企業食材CD]
                    --全部門発注店舗（部門数が2件以上）の場合は仕入先選択のある発注分類のみ
                    AND (IsNull([M_部門].[部門数], 0) <= 1 OR [M_発注分類選択].[企業CD] Is Not NULL)
                )
          OR EXISTS
                (SELECT *
                   FROM [M_業態発注分類] WITH(NOLOCK)
                   LEFT JOIN
                        [M_業態ｵｰﾀﾞﾌﾞｯｸ] WITH(NOLOCK)
                     ON [M_業態ｵｰﾀﾞﾌﾞｯｸ].[企業CD] = [M_業態発注分類].[企業CD]
                    AND [M_業態ｵｰﾀﾞﾌﾞｯｸ].[業態CD] = [M_業態発注分類].[業態CD]
                    AND [M_業態ｵｰﾀﾞﾌﾞｯｸ].[発注分類CD] = [M_業態発注分類].[発注分類CD]
                   LEFT JOIN
                        [M_発注分類選択] WITH(NOLOCK)
                     ON [M_発注分類選択].[企業CD] = [M_業態発注分類].[企業CD]
                    AND [M_発注分類選択].[店舗CD] = [M_店舗].[店舗CD]
                    AND [M_発注分類選択].[仕入先CD] = [M_業者企業食材].[業者CD]
                    AND [M_発注分類選択].[発注分類CD] = [M_業態発注分類].[発注分類CD]
                    AND [M_発注分類選択].[業店判断ﾌﾗｸﾞ] = 0
                  WHERE [M_業態発注分類].[企業CD] = TMP.[企業CD]
                    AND [M_業態発注分類].[業態CD] = [M_店舗].[業態CD]
                    AND [M_業態発注分類].[使用開始日] <= CONVERT(VARCHAR, @varNengappi, 111)
                    AND [M_業態発注分類].[使用終了日] >= CONVERT(VARCHAR, @varNengappi, 111)
                    AND [M_業態発注分類].[使用区分] IN (0, 1)
                    AND [M_業態ｵｰﾀﾞﾌﾞｯｸ].[食材CD] = TMP.[企業食材CD]
                    --全部門発注店舗（部門数が2件以上）の場合は仕入先選択のある発注分類のみ
                    AND (IsNull([M_部門].[部門数], 0) <= 1 OR [M_発注分類選択].[企業CD] Is Not NULL)
                )
         )
     )
     --▲▲▲ オーダーブック関連の絞り込み ▲▲▲
     
     --現時点の閉店店舗を除外
     AND NOT EXISTS
         (SELECT * FROM [M_店舗詳細] WITH(NOLOCK)
             WHERE [M_店舗詳細].[企業CD] = [M_店舗].[企業CD]
                 AND [M_店舗詳細].[店舗CD] = [M_店舗].[店舗CD]
                 AND [M_店舗詳細].[aspitデータ終了日付] < CONVERT(VARCHAR, @varNengappi, 111)
         )   
     --現時点の取引終了仕入先を除外
     AND EXISTS 
          (SELECT * FROM [M_店舗仕入先選択] WITH(NOLOCK)
            WHERE [M_店舗仕入先選択].[企業CD] = [M_店舗].[企業CD]
              AND [M_店舗仕入先選択].[店舗CD] = [M_店舗].[店舗CD]
              AND [M_店舗仕入先選択].[仕入先CD] = [M_業者企業食材].[業者CD]
              AND [M_店舗仕入先選択].[取引終了日] >= CONVERT(VARCHAR, @varNengappi, 111)
          )
     --食材使用設定情報で使用不可の食材を除く
     AND NOT EXISTS
       (SELECT * FROM [M_使用食材選択] WITH(NOLOCK)
         WHERE [M_使用食材選択].[企業CD] = [M_店舗].[企業CD]
           AND [M_使用食材選択].[KeyCD] = [M_店舗].[業態CD]
           AND [M_使用食材選択].[区分] = 0
           AND [M_使用食材選択].[企業食材CD] = TMP.[企業食材CD] 
       )
     AND NOT EXISTS
       (SELECT * FROM [M_使用食材選択] WITH(NOLOCK)
         WHERE [M_使用食材選択].[企業CD] = [M_店舗].[企業CD]
           AND [M_使用食材選択].[KeyCD] = [M_店舗].[店舗CD]
           AND [M_使用食材選択].[区分] = 1
           AND [M_使用食材選択].[企業食材CD] = TMP.[企業食材CD] 
       )
     -- M_店舗別食材終了日設定/M_業態別食材終了日設定を考慮する。
     AND  CASE WHEN ISNULL([M_業態別食材終了日設定].[取扱終了日_発注仕入],'9999/99/99') < ISNULL([M_店舗別食材終了日設定].[取扱終了日_発注仕入],'9999/99/99')
               THEN ISNULL([M_業態別食材終了日設定].[取扱終了日_発注仕入],'9999/99/99')
               ELSE ISNULL([M_店舗別食材終了日設定].[取扱終了日_発注仕入],'9999/99/99')
           END >= CONVERT(VARCHAR, @varNengappi, 111)
    
     -- 大分類CDが700以上のデータは除く ※ウオクニ様要望対応(「事務手数料」「その他仕入」「その他　雑貨類」の文字が含まれる食材は除外する)
     AND TMP.大分類CD < 700
     -- 出力対象外となる大分類CDは除く(今後ウオクニ様より追加の可能性を考慮し、テーブル管理)
     AND NOT EXISTS 
     (SELECT * FROM [M_食材マスタ情報出力_検索条件_対象外大分類] WITH(NOLOCK)
       WHERE [M_食材マスタ情報出力_検索条件_対象外大分類].[企業CD] = TMP.[企業CD]
         AND [M_食材マスタ情報出力_検索条件_対象外大分類].[大分類CD] = TMP.[大分類CD]
         AND [M_食材マスタ情報出力_検索条件_対象外大分類].[パターンCD] = @numPatternCode
     )
         
    IF @@error = 0
    BEGIN
        RETURN 0
    END
    ELSE
    BEGIN
        RETURN -1
    END
    
END


