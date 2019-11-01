if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_A_日別売上F作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_A_日別売上F作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_W_DL_A_日別売上F作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_A_日別売上F作成1]
 *  機能概要    : A_日別売上FのデータをW_DL_A_日別売上Fへ登録
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *              : Rev 18.8.8   No.18_034 売上データダウンロード項目追加の件②(s-853) by 藤本
 *              : Rev 19.9.10  No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 白水
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_A_日別売上F]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_A_日別売上F]
	(
	     [SESSIONID]
	    ,[作成日時]
	    ,[サーバー名]
	    ,[企業CD]
	    ,[店舗CD]
	    ,[売上日]
	    ,[予算_金額]
	    ,[予算_客数]
	    ,[予算_値引金額]
	    ,[総売上]
	    ,[割引件数]
	    ,[割引金額]
	    ,[値引件数]
	    ,[値引金額]
	    ,[販促券件数]
	    ,[販促券金額]
	    ,[ｻｰﾋﾞｽ料]
	    ,[純売上]
	    ,[外税対象売上]
	    ,[外税対象売上_標準税率分]
	    ,[外税対象売上_軽減税率分]
	    ,[内税対象売上]
	    ,[内税対象売上_標準税率分]
	    ,[内税対象売上_軽減税率分]
	    ,[非課税対象売上]
	    ,[消費税]
	    ,[消費税_標準税率分]
	    ,[消費税_軽減税率分]
	    ,[内税消費税]
	    ,[内税消費税_標準税率分]
	    ,[内税消費税_軽減税率分]
	    ,[組数]
	    ,[客数]
	    ,[端数値引件数]
	    ,[端数値引金額]
	    ,[値割引税]
	    ,[原価予算_金額]
	    ,[人件費予算_金額] 
	) 
	SELECT
	     [W_DL_抽出対象企業店舗年月日].[SESSIONID]
	    ,[W_DL_抽出対象企業店舗年月日].[作成日時]
	    ,[W_DL_抽出対象企業店舗年月日].[サーバー名]
	    ,[W_DL_抽出対象企業店舗年月日].[企業CD]
	    ,[W_DL_抽出対象企業店舗年月日].[店舗CD]
	    ,[W_DL_抽出対象企業店舗年月日].[年月日] AS [売上日]
	    ,[A_日別売上予算F].[金額] AS [予算_金額]
	    ,[A_日別売上予算F].[客数] AS [予算_客数]
	    ,[A_日別売上予算F].[値引金額] AS [予算_値引金額]
	    ,[A_日別売上F].[総売上]
	    ,[A_日別売上F].[割引件数]
	    ,[A_日別売上F].[割引金額]
	    ,[A_日別売上F].[値引件数]
	    ,[A_日別売上F].[値引金額]
	    ,[A_日別売上F].[販促券件数]
	    ,[A_日別売上F].[販促券金額]
	    ,[A_日別売上F].[ｻｰﾋﾞｽ料]
	    ,[A_日別売上F].[純売上]
	    ,[A_日別売上F].[外税対象売上]
	    ,[A_日別売上F].[外税対象売上_標準税率分]
	    ,[A_日別売上F].[外税対象売上_軽減税率分]
	    ,[A_日別売上F].[内税対象売上]
	    ,[A_日別売上F].[内税対象売上_標準税率分]
	    ,[A_日別売上F].[内税対象売上_軽減税率分]
	    ,[A_日別売上F].[非課税対象売上]
	    ,[A_日別売上F].[消費税]
	    ,[A_日別売上F].[消費税_標準税率分]
	    ,[A_日別売上F].[消費税_軽減税率分]
	    ,[A_日別売上F].[内税消費税]
	    ,[A_日別売上F].[内税消費税_標準税率分]
	    ,[A_日別売上F].[内税消費税_軽減税率分]
	    ,[A_日別売上F].[組数]
	    ,[A_日別売上F].[客数]
	    ,[A_日別売上F].[端数値引件数]
	    ,[A_日別売上F].[端数値引金額]
	    ,[A_日別売上F].[値割引税]
	    ,[A_日別原価予算F].[金額] AS [原価予算_金額]
	    ,[A_日別人件費予算F].[金額] AS [人件費予算_金額]
	 FROM [W_DL_抽出対象企業店舗年月日] WITH(NOLOCK)
	 LEFT JOIN
	     [A_日別売上予算F] WITH(NOLOCK)
	  ON [A_日別売上予算F].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND [A_日別売上予算F].[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND [A_日別売上予算F].[売上日] = [W_DL_抽出対象企業店舗年月日].[年月日]
	 LEFT JOIN
	     [A_日別売上F] WITH(NOLOCK)
	  ON [A_日別売上F].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND [A_日別売上F].[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND [A_日別売上F].[売上日] = [W_DL_抽出対象企業店舗年月日].[年月日]
	 LEFT JOIN
	     [A_日別原価予算F] WITH(NOLOCK)
	  ON [A_日別原価予算F].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND [A_日別原価予算F].[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND [A_日別原価予算F].[売上日] = [W_DL_抽出対象企業店舗年月日].[年月日]
	 LEFT JOIN
	     [A_日別人件費予算F] WITH(NOLOCK)
	  ON [A_日別人件費予算F].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND [A_日別人件費予算F].[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND [A_日別人件費予算F].[売上日] = [W_DL_抽出対象企業店舗年月日].[年月日]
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
