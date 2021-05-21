if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_W_DL_仕入集計作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_W_DL_仕入集計作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PA_W_DL_仕入集計作成1
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PA_W_DL_仕入集計作成1]
 *  機能概要    : S_仕入伝票HFのデータを集計してW_DL_仕入集計へ登録
 *  引数        : @varSessionId				: SESSIONID（または、"プロセスID_スレッドID"）
 *              : @varCreateDate			: 作成日時
 *              : @varServerName			: サーバー名
 *              : @varTargetDateF			: 対象期間From
 *              : @varTargetDateT			: 対象期間To
 *  戻り値      : 処理レコード数
 *  備考        : 
 *  更新履歴    : Rev 16.8.2   No.16_021 売上データダウンロードの汎用項目追加（#218） 新規作成 吉村
 *              : Rev 18.8.8   No.18_034 売上データダウンロード項目追加の件②(s-853) INSERT処理を年月日ごとのカーソルによるループ処理へ修正 by 藤本
 *              : Rev 21.5.20  No.175 FC機能の強化（FCザーとFCジー間データの合算と閲覧権限設定を設ける）（s-1075） by 鈴木
 ************************************************************************/
DECLARE @TaishoDate VARCHAR(10)
DECLARE @TempDate   VARCHAR(20)
DECLARE @AspitID    NVARCHAR(60)

	SET @AspitID = @varSessionId + @varServerName;
	
	-- 事前削除
	DELETE FROM W_DL_仕入集計                      WHERE 作成日時 = @varCreateDate AND SESSIONID = @varSessionId AND サーバー名 = @varServerName;
	DELETE FROM W_バッチ連携抽出条件_選択店舗      WHERE 作成日時 = @varCreateDate AND AspitID = @AspitID;
	DELETE FROM W_S_仕入伝票HF_集約参照_合算データ WHERE 作成日時 = @varCreateDate AND AspitID = @AspitID;
	
	--抽出対象店舗登録
	INSERT INTO W_バッチ連携抽出条件_選択店舗
	     ( 作成日時
	     , AspitID
	     , 企業CD
	     , 店舗CD
	     )
	SELECT DISTINCT @varCreateDate
	     , @AspitID
	     , 企業CD
	     , 店舗CD
	  FROM W_DL_抽出対象企業店舗年月日
	 WHERE SESSIONID  = @varSessionId
	   AND 作成日時   = @varCreateDate
	   AND サーバー名 = @varServerName
	
	--年月日カーソル準備
	DECLARE DateCursor CURSOR FOR
        SELECT 年月日
	      FROM W_DL_抽出対象企業店舗年月日
	     WHERE [SESSIONID] = @varSessionId
	       AND [作成日時] = @varCreateDate
	       AND [サーバー名] = @varServerName
		GROUP BY 年月日
	
	OPEN DateCursor

	FETCH NEXT FROM DateCursor
    INTO @TaishoDate;

	WHILE @@FETCH_STATUS = 0
	BEGIN
	
		--仕入集約プロシージャ呼び出し
		SET @TempDate = @TaishoDate+@TaishoDate;
		EXEC [dbo].[PS_仕入伝票_集約参照_合算データ作成] @varCreateDate, @AspitID, 1, @TempDate, '', 1;
		IF @@error <> 0
		BEGIN
			CLOSE DateCursor;
			DEALLOCATE DateCursor;
			RETURN -1
		END
		
		--次データへ
		FETCH NEXT FROM DateCursor
		INTO @TaishoDate;
	
	END
	
	CLOSE DateCursor;
	DEALLOCATE DateCursor;
	
	
	--[W_DL_仕入集計]にデータ登録
	INSERT INTO W_DL_仕入集計
	     ( SESSIONID
	     , 作成日時
	     , サーバー名
	     , 企業CD
	     , 店舗CD
	     , 精算仕入日
	     , 経費科目店舗伝票合計金額
	     , 経費科目店舗伝票外税対象金額
	     , 経費科目店舗伝票外税消費税金額
	     , 経費科目伝票合計金額
	     , 経費科目伝票外税対象金額
	     , 経費科目伝票外税消費税金額
	     , 仕入科目店舗伝票合計金額
	     , 仕入科目店舗伝票外税対象金額
	     , 仕入科目店舗伝票外税消費税金額
	     , 仕入科目伝票合計金額
	     , 仕入科目伝票外税対象金額
	     , 仕入科目伝票外税消費税金額
	     )
	SELECT W_DL_抽出対象企業店舗年月日.SESSIONID
	     , W_DL_抽出対象企業店舗年月日.作成日時
	     , W_DL_抽出対象企業店舗年月日.サーバー名
	     , W_DL_抽出対象企業店舗年月日.企業CD
	     , W_DL_抽出対象企業店舗年月日.店舗CD
	     , W_DL_抽出対象企業店舗年月日.年月日
	     , 仕入集計.経費科目店舗伝票合計金額
	     , 仕入集計.経費科目店舗伝票外税対象金額
	     , 仕入集計.経費科目店舗伝票外税消費税金額
	     , 仕入集計.経費科目伝票合計金額
	     , 仕入集計.経費科目伝票外税対象金額
	     , 仕入集計.経費科目伝票外税消費税金額
	     , 仕入集計.仕入科目店舗伝票合計金額
	     , 仕入集計.仕入科目店舗伝票外税対象金額
	     , 仕入集計.仕入科目店舗伝票外税消費税金額
	     , 仕入集計.仕入科目伝票合計金額
	     , 仕入集計.仕入科目伝票外税対象金額
	     , 仕入集計.仕入科目伝票外税消費税金額
	  FROM W_DL_抽出対象企業店舗年月日
	  LEFT JOIN
	       (SELECT 企業CD
	             , 店舗CD
	             , 精算仕入日
	             , SUM(CASE WHEN 経費区分 =  1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 店舗伝票合計金額       ELSE 0 END) AS 経費科目店舗伝票合計金額
	             , SUM(CASE WHEN 経費区分 =  1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 店舗伝票外税対象金額   ELSE 0 END) AS 経費科目店舗伝票外税対象金額
	             , SUM(CASE WHEN 経費区分 =  1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 店舗伝票外税消費税金額 ELSE 0 END) AS 経費科目店舗伝票外税消費税金額
	             , SUM(CASE WHEN 経費区分 =  1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 伝票合計金額           ELSE 0 END) AS 経費科目伝票合計金額
	             , SUM(CASE WHEN 経費区分 =  1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 伝票外税対象金額       ELSE 0 END) AS 経費科目伝票外税対象金額
	             , SUM(CASE WHEN 経費区分 =  1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 伝票外税消費税金額     ELSE 0 END) AS 経費科目伝票外税消費税金額
	             , SUM(CASE WHEN 経費区分 <> 1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 店舗伝票合計金額       ELSE 0 END) AS 仕入科目店舗伝票合計金額
	             , SUM(CASE WHEN 経費区分 <> 1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 店舗伝票外税対象金額   ELSE 0 END) AS 仕入科目店舗伝票外税対象金額
	             , SUM(CASE WHEN 経費区分 <> 1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 店舗伝票外税消費税金額 ELSE 0 END) AS 仕入科目店舗伝票外税消費税金額
	             , SUM(CASE WHEN 経費区分 <> 1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 伝票合計金額           ELSE 0 END) AS 仕入科目伝票合計金額
	             , SUM(CASE WHEN 経費区分 <> 1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 伝票外税対象金額       ELSE 0 END) AS 仕入科目伝票外税対象金額
	             , SUM(CASE WHEN 経費区分 <> 1 THEN (CASE WHEN 伝票区分 = 1 THEN -1 ELSE 1 END) * 伝票外税消費税金額     ELSE 0 END) AS 仕入科目伝票外税消費税金額
	          FROM W_S_仕入伝票HF_集約参照_合算データ WK WITH(NOLOCK)
	         WHERE WK.作成日時 = @varCreateDate
	           AND WK.AspitID  = @AspitID
	         GROUP BY
	               企業CD
	             , 店舗CD
	             , 精算仕入日
	       ) 仕入集計
	    ON 仕入集計.企業CD = W_DL_抽出対象企業店舗年月日.企業CD
	   AND 仕入集計.店舗CD = W_DL_抽出対象企業店舗年月日.店舗CD
	   AND 仕入集計.精算仕入日 = W_DL_抽出対象企業店舗年月日.年月日
	 WHERE SESSIONID = @varSessionId
	   AND 作成日時 = @varCreateDate
	   AND サーバー名 = @varServerName
	
	--エラー処理
	IF @@error <> 0
	BEGIN
		RETURN -1
	END
	
	--正常終了
	RETURN 0
	
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
