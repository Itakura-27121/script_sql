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
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_抽出対象企業店舗年月日]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_抽出対象企業店舗年月日]
	(
	     [SESSIONID]
	    ,[作成日時]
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
	     @varSessionId AS [SESSIONID]
	    ,@varCreateDate AS [作成日時]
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
