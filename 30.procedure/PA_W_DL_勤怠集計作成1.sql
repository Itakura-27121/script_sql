if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_勤怠集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_勤怠集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_W_DL_勤怠集計作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_勤怠集計作成1]
 *  機能概要    : B_勤怠F,B_勤怠ｻﾌﾞF,B_応援Fのデータを集計してW_DL_勤怠集計へ登録
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *              : Rev 19.2.5   No.17_088 勤怠大改修PJ_2次（s-682） 勤怠2018対応 by 吉村
 *              : Rev 20.11.24 No.194 売上データDLの労働時間集計の正常化（s-1082） by 鈴木
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_勤怠集計]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_勤怠集計]
	(
	     [SESSIONID]
	    ,[作成日時]
	    ,[サーバー名]
	    ,[企業CD]
	    ,[店舗CD]
	    ,[年月日]
	    ,[社員労働時間H]
	    ,[ＰＡ労働時間H]
	    ,[社員人件費]
	    ,[ＰＡ人件費]
	    ,[人件費]
	    ,[自店交通費金額]
	    ,[応援元負担交通費]
	    ,[ｶｳﾝﾄ1金額]
	    ,[ｶｳﾝﾄ2金額]
	    ,[ｶｳﾝﾄ3金額]
	    ,[ｶｳﾝﾄ4金額]
	    ,[ｶｳﾝﾄ5金額]
	) 
	SELECT
	     [W_DL_抽出対象企業店舗年月日].[SESSIONID]
	    ,[W_DL_抽出対象企業店舗年月日].[作成日時]
	    ,[W_DL_抽出対象企業店舗年月日].[サーバー名]
	    ,[W_DL_抽出対象企業店舗年月日].[企業CD]
	    ,[W_DL_抽出対象企業店舗年月日].[店舗CD]
	    ,[W_DL_抽出対象企業店舗年月日].[年月日]
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.社員労働時間H ELSE 勤怠集計.社員労働時間H END AS 社員労働時間H
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.ＰＡ労働時間H ELSE 勤怠集計.ＰＡ労働時間H END AS ＰＡ労働時間H
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.社員人件費 ELSE 勤怠集計.社員人件費 END AS 社員人件費
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.ＰＡ人件費 ELSE 勤怠集計.ＰＡ人件費 END AS ＰＡ人件費
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.人件費 ELSE 勤怠集計.人件費 END AS 人件費
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.自店交通費金額 ELSE 勤怠集計.自店交通費金額 END AS 自店交通費金額
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.応援元負担交通費 ELSE 勤怠集計.応援元負担交通費 END AS 応援元負担交通費
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.ｶｳﾝﾄ1金額 ELSE 勤怠集計.ｶｳﾝﾄ1金額 END AS ｶｳﾝﾄ1金額
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.ｶｳﾝﾄ2金額 ELSE 勤怠集計.ｶｳﾝﾄ2金額 END AS ｶｳﾝﾄ2金額
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.ｶｳﾝﾄ3金額 ELSE 勤怠集計.ｶｳﾝﾄ3金額 END AS ｶｳﾝﾄ3金額
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.ｶｳﾝﾄ4金額 ELSE 0 END AS ｶｳﾝﾄ4金額
	    ,CASE WHEN ISNULL([M_勤怠基本].[勤怠使用区分], 1) = 2 THEN 勤怠集計2018.ｶｳﾝﾄ5金額 ELSE 0 END AS ｶｳﾝﾄ5金額
	 FROM [W_DL_抽出対象企業店舗年月日] WITH(NOLOCK)
	 LEFT JOIN [M_勤怠基本] WITH(NOLOCK)
	   ON [M_勤怠基本].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 LEFT JOIN
	 (SELECT
	     [B_勤怠F].[企業CD]
	    ,[B_勤怠F].[店舗CD]
	    ,[B_勤怠F].[年月日]
	    ,SUM(CASE WHEN [M_社員].[社員区分] = 0 THEN [B_勤怠F].[実労働時間] ELSE 0 END) AS 社員労働時間H
	    ,SUM(CASE WHEN [M_社員].[社員区分] <> 0 THEN [B_勤怠F].[実労働時間] ELSE 0 END) AS ＰＡ労働時間H
	    ,SUM(CASE WHEN [M_社員].[社員区分] = 0 THEN [B_勤怠F].[人件費]+[B_勤怠ｻﾌﾞF].[月給人件費] ELSE 0 END) AS 社員人件費
	    ,SUM(CASE WHEN [M_社員].[社員区分] <> 0 THEN [B_勤怠F].[人件費]+[B_勤怠ｻﾌﾞF].[月給人件費] ELSE 0 END) AS ＰＡ人件費
	    ,SUM([B_勤怠F].[人件費]+[B_勤怠ｻﾌﾞF].[月給人件費]) AS 人件費
	    ,SUM([B_勤怠ｻﾌﾞF].[交通費]) AS 自店交通費金額
	    ,SUM([B_応援F].[応援元負担交通費]) AS 応援元負担交通費
	    ,SUM([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額1]) AS ｶｳﾝﾄ1金額
	    ,SUM([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額2]) AS ｶｳﾝﾄ2金額
	    ,SUM([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額3]) AS ｶｳﾝﾄ3金額
	  FROM [B_勤怠F] WITH(NOLOCK)
	  INNER JOIN [M_社員] WITH(NOLOCK)
	  ON [M_社員].[企業CD] = [B_勤怠F].[企業CD]
	  AND [M_社員].[社員CD] = [B_勤怠F].[社員CD]
	  LEFT JOIN [B_勤怠ｻﾌﾞF] WITH(NOLOCK)
	  ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠F].[企業CD]
	  AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠F].[社員CD]
	  AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠F].[年月日]
	  LEFT JOIN
           (SELECT 企業CD
                 , 社員CD
                 , 年月日
                 , SUM(CASE WHEN 交通費支払元 = 0 THEN 応援交通費 ELSE 0 END) AS 応援元負担交通費
              FROM B_応援F WITH(NOLOCK)
             GROUP BY
                   企業CD
                 , 社員CD
                 , 年月日
	       ) B_応援F
	  ON [B_応援F].[企業CD] = [B_勤怠F].[企業CD]
	  AND [B_応援F].[社員CD] = [B_勤怠F].[社員CD]
	  AND [B_応援F].[年月日] = [B_勤怠F].[年月日]
	  GROUP BY
	     [B_勤怠F].[企業CD]
	    ,[B_勤怠F].[店舗CD]
	    ,[B_勤怠F].[年月日]
	 )
	  AS 勤怠集計
	  ON 勤怠集計.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND 勤怠集計.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND 勤怠集計.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日]
	 LEFT JOIN
	 (SELECT
	     [B_勤怠実績F].[企業CD]
	    ,[B_勤怠実績F].[店舗CD]
	    ,[B_勤怠実績F].[年月日]
	    ,SUM(CASE WHEN [M_社員].[社員区分] = 0 THEN [B_勤怠実績F].[実労働時間] ELSE 0 END) AS 社員労働時間H
	    ,SUM(CASE WHEN [M_社員].[社員区分] <> 0 THEN [B_勤怠実績F].[実労働時間] ELSE 0 END) AS ＰＡ労働時間H
	    ,SUM(CASE WHEN [M_社員].[社員区分] = 0 THEN [B_勤怠実績F].[人件費] ELSE 0 END) AS 社員人件費
	    ,SUM(CASE WHEN [M_社員].[社員区分] <> 0 THEN [B_勤怠実績F].[人件費] ELSE 0 END) AS ＰＡ人件費
	    ,SUM([B_勤怠実績F].[人件費]) AS 人件費
	    ,SUM([B_勤怠実績F].[交通費]) AS 自店交通費金額
	    ,SUM([B_応援実績F].[応援元負担交通費]) AS 応援元負担交通費
	    ,SUM([B_勤怠実績F].[ｶｳﾝﾄ金額1]+ISNULL([B_応援実績F].[ｶｳﾝﾄ金額1],0)) AS ｶｳﾝﾄ1金額
	    ,SUM([B_勤怠実績F].[ｶｳﾝﾄ金額2]+ISNULL([B_応援実績F].[ｶｳﾝﾄ金額2],0)) AS ｶｳﾝﾄ2金額
	    ,SUM([B_勤怠実績F].[ｶｳﾝﾄ金額3]+ISNULL([B_応援実績F].[ｶｳﾝﾄ金額3],0)) AS ｶｳﾝﾄ3金額
	    ,SUM([B_勤怠実績F].[ｶｳﾝﾄ金額4]+ISNULL([B_応援実績F].[ｶｳﾝﾄ金額4],0)) AS ｶｳﾝﾄ4金額
	    ,SUM([B_勤怠実績F].[ｶｳﾝﾄ金額5]+ISNULL([B_応援実績F].[ｶｳﾝﾄ金額5],0)) AS ｶｳﾝﾄ5金額
	  FROM [B_勤怠実績F] WITH(NOLOCK)
	  INNER JOIN [M_社員] WITH(NOLOCK)
	  ON [M_社員].[企業CD] = [B_勤怠実績F].[企業CD]
	  AND [M_社員].[社員CD] = [B_勤怠実績F].[社員CD]
	  LEFT JOIN
           (SELECT 企業CD
                 , 社員CD
                 , 年月日
                 , SUM(CASE WHEN 交通費支払元 = 0 THEN 応援交通費 ELSE 0 END) AS 応援元負担交通費
                 , SUM(ISNULL(ｶｳﾝﾄ金額1,0)) AS ｶｳﾝﾄ金額1
                 , SUM(ISNULL(ｶｳﾝﾄ金額2,0)) AS ｶｳﾝﾄ金額2
                 , SUM(ISNULL(ｶｳﾝﾄ金額3,0)) AS ｶｳﾝﾄ金額3
                 , SUM(ISNULL(ｶｳﾝﾄ金額4,0)) AS ｶｳﾝﾄ金額4
                 , SUM(ISNULL(ｶｳﾝﾄ金額5,0)) AS ｶｳﾝﾄ金額5
              FROM B_応援実績F WITH(NOLOCK)
             GROUP BY
                   企業CD
                 , 社員CD
                 , 年月日
	       ) B_応援実績F
	  ON [B_応援実績F].[企業CD] = [B_勤怠実績F].[企業CD]
	  AND [B_応援実績F].[社員CD] = [B_勤怠実績F].[社員CD]
	  AND [B_応援実績F].[年月日] = [B_勤怠実績F].[年月日]
	  GROUP BY
	     [B_勤怠実績F].[企業CD]
	    ,[B_勤怠実績F].[店舗CD]
	    ,[B_勤怠実績F].[年月日]
	 )
	  AS 勤怠集計2018
	  ON 勤怠集計2018.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND 勤怠集計2018.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND 勤怠集計2018.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日]
	 WHERE [W_DL_抽出対象企業店舗年月日].[SESSIONID] = @varSessionId
	   AND [W_DL_抽出対象企業店舗年月日].[作成日時] = @varCreateDate
	   AND [W_DL_抽出対象企業店舗年月日].[サーバー名] = @varServerName
	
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
