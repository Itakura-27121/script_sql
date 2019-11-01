if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_会計連携アイビーIF_仕入]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_会計連携アイビーIF_仕入]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PS_会計連携アイビーIF_仕入
	 @varTargetKikanFrom varchar(10)			/* 抽出期間From */
	,@varTargetKikanTo   varchar(10)			/* 抽出期間To */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PS_会計連携アイビーIF_仕入
 *	機能概要	: アイビーSMILE連携の仕入データ実行前のストアドプロシージャ
 *	引数		: varTargetKikanFrom    : 抽出期間From
 *				: varTargetKikanTo		: 抽出期間To
 *	戻値		: なし
 *	備考		: アイビー(企業CD:54121868)の仕入連携パターン(パターンCD:52)に特化
 *	更新履歴	: Rev 15.8.7 新規作成 by 鈴木
 *              : Rev 15.9.8 バッチ起動時にデータ登録がされないバグ修正 by 鈴木
 ************************************************************************/
DECLARE @varLastChushutsuDateTime varchar(19)	/* 最終抽出日時 */

	/********************************************************
	    バッチ起動の場合、抽出期間を取得
	 ********************************************************/
	IF (@varTargetKikanFrom Is Null) OR (@varTargetKikanFrom = '') OR (@varTargetKikanFrom = 'Null')
	BEGIN
		--前回抽出日時を取得
		SELECT @varLastChushutsuDateTime = ISNULL(MAX(L_会計連携DL履歴.処理開始日時),'')
		  FROM L_会計連携DL履歴
		 WHERE L_会計連携DL履歴.企業CD = 54121868
		   AND L_会計連携DL履歴.ﾊﾟﾀｰﾝCD = 52
		   AND L_会計連携DL履歴.処理結果区分 IN (8, 9)
		--エラーチェック
		IF @@error <> 0 GOTO Error_Return

		--対象期間を取得
		SELECT @varTargetKikanFrom = LEFT(dbo.fn_GetGetsudoHanni2(MIN(G_在庫締管理F.締年月), M_企業.決算日, M_企業.月度ﾌﾗｸﾞ),10)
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
	END


	/********************************************************
	    ワークテーブルの既存データを削除
	 ********************************************************/
	DELETE
	  FROM WS_会計連携アイビーIF_仕入
	 WHERE 企業CD = 54121868
	   AND 精算仕入日 >= @varTargetKikanFrom
	   AND 精算仕入日 <= @varTargetKikanTo
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return


	/********************************************************
	    ワークテーブルに対象データを登録
	 ********************************************************/
	INSERT INTO WS_会計連携アイビーIF_仕入
	     ( SESSIONID
		 , 作成日時
		 , 企業CD
		 , 店舗CD
		 , 部門CD
		 , 仕入先CD
		 , 科目CD
		 , 伝票区分
		 , 精算仕入日
		 , 企業伝票番号
		 , 伝票外税消費税金額
		 )
	SELECT 'PROCEDURE'
	     , replace(CONVERT([varchar],getdate(),(120)),'-','/')
		 , 企業CD
		 , 店舗CD
		 , 部門CD
		 , 仕入先CD
		 , 科目CD
		 , 伝票区分
		 , 精算仕入日
		 , 企業伝票番号
		 , 伝票外税消費税金額
	  FROM S_仕入伝票HF
	 WHERE 企業CD = 54121868
	   AND 精算仕入日 >= @varTargetKikanFrom
	   AND 精算仕入日 <= @varTargetKikanTo
	   AND NOT EXISTS (
	        SELECT *
			  FROM WS_会計連携アイビーIF_仕入
			 WHERE WS_会計連携アイビーIF_仕入.企業CD = S_仕入伝票HF.企業CD
			   AND WS_会計連携アイビーIF_仕入.企業伝票番号 = S_仕入伝票HF.企業伝票番号
		   )
	--エラーチェック
	IF @@error <> 0 GOTO Error_Return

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
