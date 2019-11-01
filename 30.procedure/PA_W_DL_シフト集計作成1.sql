if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_シフト集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_シフト集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_W_DL_シフト集計作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_シフト集計作成1]
 *  機能概要    : E_勤怠Fのデータを集計してW_DL_シフト集計へ登録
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
	DELETE FROM [W_DL_シフト集計]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName
	

	-- SQL発行
	INSERT INTO [W_DL_シフト集計]
	(
	     [SESSIONID]
	    ,[作成日時]
	    ,[サーバー名]
	    ,[企業CD]
	    ,[店舗CD]
	    ,[年月日]
	    ,[社員シフト予定時間H]
	    ,[ＰＡシフト予定時間H]
	) 
	SELECT
	     [W_DL_抽出対象企業店舗年月日].[SESSIONID]
	    ,[W_DL_抽出対象企業店舗年月日].[作成日時]
	    ,[W_DL_抽出対象企業店舗年月日].[サーバー名]
	    ,[W_DL_抽出対象企業店舗年月日].[企業CD]
	    ,[W_DL_抽出対象企業店舗年月日].[店舗CD]
	    ,[W_DL_抽出対象企業店舗年月日].[年月日]
	    ,シフト集計.社員シフト予定時間H
	    ,シフト集計.ＰＡシフト予定時間H
	 FROM [W_DL_抽出対象企業店舗年月日] WITH(NOLOCK)
	 LEFT JOIN
	 (SELECT
	     [E_勤怠F].[企業CD]
	    ,[E_勤怠F].[店舗CD]
	    ,[E_勤怠F].[年月日]
	    ,SUM(CASE WHEN [M_社員].[社員区分] = 0 THEN [E_勤怠F].[実労働時間] ELSE 0 END) AS 社員シフト予定時間H
	    ,SUM(CASE WHEN [M_社員].[社員区分] <> 0 THEN [E_勤怠F].[実労働時間] ELSE 0 END) AS ＰＡシフト予定時間H
	  FROM [E_勤怠F] WITH(NOLOCK)
	  INNER JOIN [M_社員] WITH(NOLOCK)
	  ON [M_社員].[企業CD] = [E_勤怠F].[企業CD]
	  AND [M_社員].[社員CD] = [E_勤怠F].[社員CD]
	  GROUP BY
	     [E_勤怠F].[企業CD]
	    ,[E_勤怠F].[店舗CD]
	    ,[E_勤怠F].[年月日]
	 )
	  AS シフト集計
	  ON シフト集計.[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	 AND シフト集計.[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	 AND シフト集計.[年月日] = [W_DL_抽出対象企業店舗年月日].[年月日]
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
