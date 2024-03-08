if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_A_日別売上F集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_A_日別売上F集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PA_W_DL_A_日別売上F集計作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_A_日別売上F集計作成1]
 *  機能概要    : A_日別売上Fを集計しW_DL_A_日別売上F集計へ登録
 *  引数        : @varSessionId             : SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate            : 作成日時
 *              : @varServerName            : サーバー名
 *              : @varTargetDateF           : 対象期間From
 *              : @varTargetDateT           : 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 24.3.7   V2A9-500 売上データダウンロードへの「客数合計」項目追加（s-1224） 新規作成 by 森口
 ************************************************************************/
	
	-- 事前削除
	DELETE FROM [W_DL_A_日別売上F集計]
	WHERE [SESSIONID] = @varSessionId
	AND [作成日時] = @varCreateDate
	AND [サーバー名] = @varServerName

	-- SQL発行
	INSERT INTO [W_DL_A_日別売上F集計]
	(
	      [作成日時]
	    , [SESSIONID]
	    , [サーバー名]
	    , [企業CD]
	    , [企業名]
	    , [業態CD]
	    , [業態名称]
	    , [地区CD]
	    , [地区名称]
	    , [ASPIT店舗CD]
	    , [自社店舗CD]
	    , [店舗名]
	    , [部門CD]
	    , [部門名称]
	    , [売上日]
	    , [ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]
	    , [ﾒﾆｭｰ部門CD]
	    , [ﾒﾆｭｰCD]
	    , [ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称]
	    , [ﾒﾆｭｰ部門名称]
	    , [ﾒﾆｭｰ名称]
	    , [数量]
	    , [売価]
	    , [原価]
	    , [売価金額]
	    , [原価金額]
	    , [総売上]
	    , [割引件数]
	    , [割引金額]
	    , [値引件数]
	    , [値引金額]
	    , [販促券件数]
	    , [販促券金額]
	    , [ｻｰﾋﾞｽ料]
	    , [純売上]
	    , [外税対象売上]
	    , [外税対象売上_標準税率分]
	    , [外税対象売上_軽減税率分]
	    , [内税対象売上]
	    , [内税対象売上_標準税率分]
	    , [内税対象売上_軽減税率分]
	    , [非課税対象売上]
	    , [消費税]
	    , [消費税_標準税率分]
	    , [消費税_軽減税率分]
	    , [内税消費税]
	    , [内税消費税_標準税率分]
	    , [内税消費税_軽減税率分]
	    , [組数]
	    , [客数]
	    , [客数合計]
	    , [値割引税]
	    , [曜日区分]
	    , [休日区分]
	    , [休日前区分]
	) 
	SELECT
	      [W_DL_抽出対象企業店舗年月日].[作成日時]
	    , [W_DL_抽出対象企業店舗年月日].[SESSIONID]
	    , [W_DL_抽出対象企業店舗年月日].[サーバー名]
	 FROM [W_DL_抽出対象企業店舗年月日] WITH(NOLOCK)
	 LEFT JOIN
	      (SELECT W_DL_抽出対象企業店舗年月日.企業CD
	            , W_DL_抽出対象企業店舗年月日.店舗CD
	            , sum(A_日別売上F.客数) as 客数合計
	         FROM W_DL_抽出対象企業店舗年月日 WITH(NOLOCK)
	         LEFT JOIN A_日別売上F WITH(NOLOCK)
	                ON A_日別売上F.企業CD = W_DL_抽出対象企業店舗年月日.企業CD
	               AND A_日別売上F.店舗CD = W_DL_抽出対象企業店舗年月日.店舗CD
	               AND A_日別売上F.売上日 = W_DL_抽出対象企業店舗年月日.年月日
	        WHERE [W_DL_抽出対象企業店舗年月日].[SESSIONID] = @varSessionId
	          AND [W_DL_抽出対象企業店舗年月日].[作成日時] = @varCreateDate
	          AND [W_DL_抽出対象企業店舗年月日].[サーバー名] = @varServerName
	        GROUP BY W_DL_抽出対象企業店舗年月日.企業CD
	               , W_DL_抽出対象企業店舗年月日.店舗CD) 客数集計
	        ON 客数集計.企業CD = W_DL_抽出対象企業店舗年月日.企業CD
	       AND 客数集計.店舗CD = W_DL_抽出対象企業店舗年月日.店舗CD
	 LEFT JOIN
	      [VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ] WITH(NOLOCK)
	   ON [VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ].[企業CD] = [W_DL_抽出対象企業店舗年月日].[企業CD]
	  AND [VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ].[店舗CD] = [W_DL_抽出対象企業店舗年月日].[店舗CD]
	  AND [VA_日別ﾒﾆｭｰ_日別売上ﾃﾞｰﾀ].[売上日] = [W_DL_抽出対象企業店舗年月日].[年月日]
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
