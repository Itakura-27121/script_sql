if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_抽出対象企業店舗年月日作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_抽出対象企業店舗年月日作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_W_DL_抽出対象企業店舗年月日作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_抽出対象企業店舗年月日作成1]
 *  機能概要    : マスタデータ等をW_DL_A_日別売上HFへ設定
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *              : Rev 21.8.3   No.241 売上データダウンロードの項目追加（s-1111） by 倉元
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_抽出対象企業店舗年月日]
	WHERE [作成日時] = @varCreateDate
	AND [SESSIONID] = @varSessionId
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_抽出対象企業店舗年月日]
	(
	    [作成日時]
	    ,[SESSIONID]
	    ,[サーバー名]
	    ,[パターンCD]
	    ,[企業CD]
	    ,[店舗CD]
	    ,[年月日]
	    ,[企業名称]
	    ,[自社管理店舗CD]
	    ,[店舗名称]
	    ,[業態CD]
	    ,[業態名称]
	    ,[地区CD]
	    ,[地区名称]
	)
	SELECT
	    @varCreateDate AS [作成日時]
	    ,@varSessionId AS [SESSIONID]
	    ,@varServerName AS [サーバー名]
	    ,0 AS [パターンCD]
	    ,[M_店舗].[企業CD]
	    ,[M_店舗].[店舗CD]
	    ,[Z_年月日].[年月日]
	    ,[M_企業].[企業名称]
	    ,CASE WHEN ISNULL([M_店舗詳細].[自社管理店舗CD],0) = 0 THEN [M_店舗].[店舗CD] ELSE [M_店舗詳細].[自社管理店舗CD] END AS [自社管理店舗CD]
	    ,[M_店舗].[店舗名称]
	    ,[M_店舗].[業態CD]
	    ,[M_業態].[業態名称]
	    ,[M_店舗].[地区CD]
	    ,[M_地区].[地区名称]
	 FROM [M_店舗] WITH(NOLOCK)
	 INNER JOIN
	     [M_企業] WITH(NOLOCK)
	  ON [M_企業].[企業CD] = [M_店舗].[企業CD]
	 CROSS JOIN
	     [Z_年月日] WITH(NOLOCK)
	 LEFT JOIN
	     [M_店舗詳細] WITH(NOLOCK)
	  ON [M_店舗詳細].[企業CD] = [M_店舗].[企業CD]
	 AND [M_店舗詳細].[店舗CD] = [M_店舗].[店舗CD]
	 LEFT JOIN
	     [M_業態] WITH(NOLOCK)
	  ON [M_業態].[企業CD] = [M_店舗].[企業CD]
	 AND [M_業態].[業態CD] = [M_店舗].[業態CD]
	 LEFT JOIN
	     [M_地区] WITH(NOLOCK)
	  ON [M_地区].[企業CD] = [M_店舗].[企業CD]
	 AND [M_地区].[地区CD] = [M_店舗].[地区CD]
	 WHERE EXISTS 
	(SELECT * FROM [WA_売上ﾃﾞｰﾀDL選択店舗] WITH(NOLOCK)
	    WHERE [WA_売上ﾃﾞｰﾀDL選択店舗].[SESSIONID] = @varSessionId
	    AND [WA_売上ﾃﾞｰﾀDL選択店舗].[作成日時] = @varCreateDate
	    AND [WA_売上ﾃﾞｰﾀDL選択店舗].[サーバー名] = @varServerName
	    AND [WA_売上ﾃﾞｰﾀDL選択店舗].[選択企業CD] = [M_店舗].[企業CD]
	    AND [WA_売上ﾃﾞｰﾀDL選択店舗].[選択店舗CD] = [M_店舗].[店舗CD]
	)
	 AND [Z_年月日].[年月日] BETWEEN @varTargetDateF AND @varTargetDateT
	
    --◆企業CD取得◆
    DECLARE @numKigyoCd				numeric(8,0)	-- 企業CD
    DECLARE @tounenFirstDay			varchar(10)		-- 当年週初日
	DECLARE @zennenFirstDay			varchar(10)		-- 前年週初日
	DECLARE @tounenBeginDay			varchar(10)		-- 当年週開始日
	DECLARE @zennenBeginDay			varchar(10)		-- 前年週開始日
	DECLARE @varZennenDate			varchar(10)		-- 前年同曜日
    DECLARE csrKigyo CURSOR FOR
	SELECT
	    [企業CD]
	FROM
	    [W_DL_抽出対象企業店舗年月日]
	WHERE
	    [作成日時] = @varCreateDate
	AND [SESSIONID] = @varSessionId
	AND [サーバー名] = @varServerName
	GROUP BY [企業CD]

    --◆カーソルのオープン◆
    OPEN csrKigyo

    --◆レコードデータの読み込み◆
    FETCH NEXT FROM csrKigyo
    INTO @numKigyoCd
    
    --◆取得レコード数分繰り返す（企業CD分）◆
    WHILE @@FETCH_STATUS <> -1
    BEGIN
        -- 当年週初日、前年週初日
        SELECT @tounenFirstDay = CASE WHEN RIGHT(@varTargetDateF, 5) < [M_企業].[週初日]
                                     THEN CAST(CAST(LEFT(@varTargetDateF, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
                                     ELSE LEFT(@varTargetDateF, 4) + '/' + [M_企業].[週初日]
                                     END
              ,@zennenFirstDay = CASE WHEN RIGHT(@varTargetDateF, 5) < [M_企業].[週初日]
                                     THEN CAST(CAST(LEFT(@varTargetDateF, 4) AS numeric) - 2 AS varchar) + '/' + [M_企業].[週初日]
                                     ELSE CAST(CAST(LEFT(@varTargetDateF, 4) AS numeric) - 1 AS varchar) + '/' + [M_企業].[週初日]
                                     END
            FROM [M_企業] WITH(NOLOCK)
            WHERE [M_企業].[企業CD] = @numKigyoCd

            -- 当年週開始日、前年週開始日
            SELECT @tounenBeginDay = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @tounenFirstDay)
                                     THEN @tounenFirstDay
                                     WHEN [M_企業].[週初曜日] < DATEPART(weekday, @tounenFirstDay)
                                     THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDay), @tounenFirstDay), 111)
                                     ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @tounenFirstDay) - 7, @tounenFirstDay), 111)
                                     END
                  ,@zennenBeginDay = CASE WHEN [M_企業].[週初曜日] = DATEPART(weekday, @zennenFirstDay)
                                     THEN @zennenFirstDay
                                     WHEN [M_企業].[週初曜日] < DATEPART(weekday, @zennenFirstDay)
                                     THEN CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDay), @zennenFirstDay), 111)
                                     ELSE CONVERT(varchar, DATEADD(dd, [M_企業].[週初曜日] - DATEPART(weekday, @zennenFirstDay) - 7, @zennenFirstDay), 111)
                                     END
            FROM [M_企業] WITH(NOLOCK)
            WHERE [M_企業].[企業CD] = @numKigyoCd

            -- 前年同曜日
            SELECT @varZennenDate = CONVERT(varchar, DATEADD(day, DATEDIFF(day, @tounenBeginDay, @varTargetDateF), @zennenBeginDay), 111)
            
            --◆前年同日・前年同曜日の更新◆
            UPDATE [W_DL_抽出対象企業店舗年月日]
            SET 前年同日 = CONVERT(varchar(10),DateAdd(year, -1, [W_DL_抽出対象企業店舗年月日].[年月日]),111)
               ,前年同曜日 = CONVERT(VARCHAR, dateadd(day,DATEDIFF(day,@varTargetDateF,@varZenNenDate),[W_DL_抽出対象企業店舗年月日].[年月日]), 111) 
            WHERE
			    [作成日時] = @varCreateDate
			AND [SESSIONID] = @varSessionId
			AND [サーバー名] = @varServerName
	        AND [企業CD] = @numKigyoCd
	           
            --◆次レコードの読み込み◆
            FETCH NEXT FROM csrKigyo 
            INTO @numKigyoCd
    END

    /* ◆カーソルを閉じる◆ */
    CLOSE csrKigyo

    /* ◆カーソルを削除◆ */
    DEALLOCATE csrKigyo

	IF @@error = 0
	BEGIN
		RETURN 0
	END
	ELSE
	BEGIN
		RETURN -1
	END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
