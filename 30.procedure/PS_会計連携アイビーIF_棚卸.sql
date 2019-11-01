if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_会計連携アイビーIF_棚卸]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_会計連携アイビーIF_棚卸]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PS_会計連携アイビーIF_棚卸
	 @varTargetKikanFrom varchar(10)			/* 抽出期間From */
	,@varTargetKikanTo   varchar(10)			/* 抽出期間To */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PS_会計連携アイビーIF_棚卸
 *	機能概要	: アイビーSMILE連携の棚卸データ実行前のストアドプロシージャ
 *	引数		: varTargetKikanFrom    : 抽出期間From
 *				: varTargetKikanTo		: 抽出期間To
 *	戻値		: なし
 *	備考		: アイビー(企業CD:54121868)の棚卸連携パターン(パターンCD:50)に特化
 *	更新履歴	: Rev 15.8.7 新規作成 by 鈴木
 ************************************************************************/
    DECLARE @numFlagRireki      numeric(1,0)  /* 履歴データ取得フラグ */
    DECLARE @numFlagTougetsu    numeric(1,0)  /* 当月データ取得フラグ */
	DECLARE @numFlagYokugetsu   numeric(1,0)  /* 翌月データ取得フラグ */
	DECLARE @varGatsudoFrom     varchar(7)    /* 月度範囲From */
    DECLARE @varGatsudoTo       varchar(7)    /* 月度範囲To */

	
	/********************************************************
		フラグ、対象期間範囲の取得
	 ********************************************************/
	IF (@varTargetKikanFrom Is Null) OR (@varTargetKikanFrom = '') OR (@varTargetKikanFrom = 'Null')
	BEGIN
		/* 【バッチ起動の場合】 */
		--前回抽出日時を取得
		DECLARE @varLastChushutsuDateTime varchar(19)  /* 最終抽出日時 */
		SELECT @varLastChushutsuDateTime = ISNULL(MAX(L_会計連携DL履歴.処理開始日時),'')
		  FROM L_会計連携DL履歴
		 WHERE L_会計連携DL履歴.企業CD = 54121868
		   AND L_会計連携DL履歴.ﾊﾟﾀｰﾝCD = 50
		   AND L_会計連携DL履歴.処理結果区分 IN (8, 9)
		--エラーチェック
		IF @@error <> 0 GOTO Error_Return

		--対象月度期間、抽出期間を取得
		SELECT @varGatsudoFrom = MIN(G_在庫締管理F.締年月)
		     , @varGatsudoTo = MAX(G_在庫締管理F.締年月)
			 , @varTargetKikanFrom = LEFT(dbo.fn_GetGetsudoHanni2(MIN(G_在庫締管理F.締年月), M_企業.決算日, M_企業.月度ﾌﾗｸﾞ),10)
		     , @varTargetKikanTo = RIGHT(dbo.fn_GetGetsudoHanni2(MAX(G_在庫締管理F.締年月), M_企業.決算日, M_企業.月度ﾌﾗｸﾞ),10)
		  FROM G_在庫締管理F 
		 INNER JOIN M_企業 
		    ON M_企業.企業CD = G_在庫締管理F.企業CD 
		 WHERE G_在庫締管理F.企業CD = 54121868
		   AND G_在庫締管理F.更新日付  >= IsNull(@varLastChushutsuDateTime, '')
		   AND G_在庫締管理F.処理ｽﾃｰﾀｽ = 2 
		 GROUP BY
		       G_在庫締管理F.企業CD
		     , M_企業.決算日
		     , M_企業.月度ﾌﾗｸﾞ
		--エラーチェック
		IF @@error <> 0 GOTO Error_Return

		--対象が存在しない場合は処理終了
		IF @varGatsudoFrom Is Null
			RETURN 0

		--データ取得フラグをセット
		SET @numFlagRireki = 1
		SET @numFlagTougetsu = 0
		SET @numFlagYokugetsu = 0

	END
	ELSE
	BEGIN
		/* 【画面起動の場合】 */
		--データ取得フラグをセット
		SELECT @numFlagRireki    = CASE WHEN @varTargetKikanFrom < 当月開始日 THEN 1 ELSE 0 END
			 , @numFlagTougetsu  = CASE WHEN @varTargetKikanFrom < 翌月開始日 AND @varTargetKikanTo >= 当月開始日 THEN 1 ELSE 0 END
			 , @numFlagYokugetsu = CASE WHEN @varTargetKikanTo >= 翌月開始日 THEN 1 ELSE 0 END
		  FROM VG_企業在庫管理期間
		 WHERE 企業CD = 54121868
		--エラーチェック
		IF @@error <> 0 GOTO Error_Return

		--月度範囲をセット
		SELECT @varGatsudoFrom = dbo.fn_GetGetsudo(@varTargetKikanFrom, 決算日, 月度ﾌﾗｸﾞ)
			 , @varGatsudoTo = dbo.fn_GetGetsudo(@varTargetKikanTo, 決算日, 月度ﾌﾗｸﾞ)
		  FROM M_企業
		 WHERE 企業CD = 54121868
		--エラーチェック
		IF @@error <> 0 GOTO Error_Return

	END


	/********************************************************
	    ワークテーブルの既存データを削除
	 ********************************************************/
	DELETE
	  FROM WS_会計連携アイビーIF_棚卸
	 WHERE 企業CD = 54121868
	   AND 年月 >= @varGatsudoFrom
	   AND 年月 <= @varGatsudoTo
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return


	/********************************************************
	    ワークテーブルに対象データを登録
	 ********************************************************/
	--履歴データを登録
	IF @numFlagRireki = 1
	BEGIN
	    INSERT INTO WS_会計連携アイビーIF_棚卸
	         ( SESSIONID
	    	 , 作成日時
	    	 , 企業CD
	    	 , 店舗CD
	    	 , 部門CD
	    	 , 企業食材CD
	    	 , 年月
			 , 当月末最終仕入単価
	    	 , 当月末棚卸数
			 , 当月末棚卸金額
	    	 )
	    SELECT 'PROCEDURE'
	         , replace(CONVERT([varchar],getdate(),(120)),'-','/')
	    	 , 企業CD
	    	 , 店舗CD
	    	 , 部門CD
	    	 , 企業食材CD
			 , 年月
			 , NULL
			 , NULL
	    	 , 当月末棚卸金額
	      FROM G_在庫履歴F
	     WHERE 企業CD = 54121868
           AND 部門CD <> 999
           AND 当月末棚卸金額 > 0
	       AND 年月 >= @varGatsudoFrom
	       AND 年月 <= @varGatsudoTo
	       AND NOT EXISTS (
	            SELECT *
	    		  FROM WS_会計連携アイビーIF_棚卸
	    		 WHERE WS_会計連携アイビーIF_棚卸.企業CD = G_在庫履歴F.企業CD
	    		   AND WS_会計連携アイビーIF_棚卸.店舗CD = G_在庫履歴F.店舗CD
	    		   AND WS_会計連携アイビーIF_棚卸.部門CD = G_在庫履歴F.部門CD
	    		   AND WS_会計連携アイビーIF_棚卸.年月   = G_在庫履歴F.年月
	    	   )
        
	    --エラーチェック
	    IF @@error <> 0 GOTO Error_Return
	END

	--当月データを登録
	IF @numFlagTougetsu = 1
	BEGIN
	    INSERT INTO WS_会計連携アイビーIF_棚卸
	         ( SESSIONID
	    	 , 作成日時
	    	 , 企業CD
	    	 , 店舗CD
	    	 , 部門CD
	    	 , 企業食材CD
	    	 , 年月
			 , 当月末最終仕入単価
	    	 , 当月末棚卸数
			 , 当月末棚卸金額
	    	 )
	    SELECT 'PROCEDURE'
	         , replace(CONVERT([varchar],getdate(),(120)),'-','/')
	    	 , 企業CD
	    	 , 店舗CD
	    	 , 部門CD
	    	 , 企業食材CD
			 , 年月
			 , 当月末最終仕入単価
	    	 , 前月末棚卸数
			    + (当月仕入入庫数 + 当月本部移動入庫数 + 当月移動入庫数 - 当月移動出庫数 + 当月生産入庫数)
                - (当月売上出庫数 + 当月生産出庫数 + 当月棚卸出庫数 + 当月ﾒﾆｭｰ廃棄数 + 当月食材廃棄数)
			 , NULL
	      FROM G_在庫F
	     WHERE 企業CD = 54121868
           AND 部門CD <> 999
           AND IsNull(当月末最終仕入単価, 0) > 0
	       AND NOT EXISTS (
	            SELECT *
	    		  FROM WS_会計連携アイビーIF_棚卸
	    		 WHERE WS_会計連携アイビーIF_棚卸.企業CD = G_在庫F.企業CD
	    		   AND WS_会計連携アイビーIF_棚卸.店舗CD = G_在庫F.店舗CD
	    		   AND WS_会計連携アイビーIF_棚卸.部門CD = G_在庫F.部門CD
	    		   AND WS_会計連携アイビーIF_棚卸.年月   = G_在庫F.年月
	    	   )
        
	    --エラーチェック
	    IF @@error <> 0 GOTO Error_Return
	END

	--翌月データを登録
	IF @numFlagYokugetsu = 1
	BEGIN
	    INSERT INTO WS_会計連携アイビーIF_棚卸
	         ( SESSIONID
	    	 , 作成日時
	    	 , 企業CD
	    	 , 店舗CD
	    	 , 部門CD
	    	 , 企業食材CD
	    	 , 年月
	    	 , 当月末最終仕入単価
	    	 , 当月末棚卸数
			 , 当月末棚卸金額
	    	 )
	    SELECT 'PROCEDURE'
	         , replace(CONVERT([varchar],getdate(),(120)),'-','/')
	    	 , 企業CD
	    	 , 店舗CD
	    	 , 部門CD
			 , 企業食材CD
	    	 , Left(Convert(Varchar, DateAdd(MONTH, 1, Convert(Date, 年月 + '/01')), 111), 7) AS 年月
	    	 , 翌月末最終仕入単価
	    	 , 前月末棚卸数
			    + (当月仕入入庫数 + 当月本部移動入庫数 + 当月移動入庫数 - 当月移動出庫数 + 当月生産入庫数)
                + (翌月仕入入庫数 + 翌月本部移動入庫数 + 翌月移動入庫数 - 翌月移動出庫数 + 翌月生産入庫数)
                - (当月売上出庫数 + 当月生産出庫数 + 当月棚卸出庫数 + 当月ﾒﾆｭｰ廃棄数 + 当月食材廃棄数)
                - (翌月売上出庫数 + 翌月生産出庫数 + 翌月棚卸出庫数 + 翌月ﾒﾆｭｰ廃棄数 + 翌月食材廃棄数)
             , NULL
	      FROM G_在庫F
	     WHERE 企業CD = 54121868
           AND 部門CD <> 999
           AND IsNull(翌月末最終仕入単価, 0) > 0
	       AND NOT EXISTS (
	            SELECT *
	    		  FROM WS_会計連携アイビーIF_棚卸
	    		 WHERE WS_会計連携アイビーIF_棚卸.企業CD = G_在庫F.企業CD
	    		   AND WS_会計連携アイビーIF_棚卸.店舗CD = G_在庫F.店舗CD
	    		   AND WS_会計連携アイビーIF_棚卸.部門CD = G_在庫F.部門CD
	    		   AND WS_会計連携アイビーIF_棚卸.年月   = Replace(Left(Convert(Varchar, DateAdd(MONTH, 1, Convert(Date, G_在庫F.年月 + '/01')), 111), 7),'/','')
	    	   )
        
	    --エラーチェック
	    IF @@error <> 0 GOTO Error_Return
	END

	--正常終了
	RETURN 0

/* エラー時処理 */
Error_Return:
	RETURN 99
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
