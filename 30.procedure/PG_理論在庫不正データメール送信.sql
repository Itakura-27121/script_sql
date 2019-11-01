
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PG_理論在庫不正データメール送信]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[PG_理論在庫不正データメール送信]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE  PROCEDURE [dbo].[PG_理論在庫不正データメール送信]
			 @taisyoShiiresakiCd int
			,@compareTime int
AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		: PG_理論在庫不正データメール送信
■	版数		: 1
■	機能概要	: 理論在庫バッチがエラーとなった場合にリカバリする処理
■	引数		: @taisyoShiiresakiCd  対象仕入先コード
■	引数		: @compareTime         比較対象とする時間(単位：時間）
■	戻り値		: 無し
■	備考		:
■	更新履歴	: Rev 17.1.20 	新規作成 by 土井
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @numBCCode numeric(4,0)			--物流センターCD

/* -------------------------------------------------------------------	*/  
/* 処理途中で残ってしまった物流センターCDを取得し、データを修正する	*/
/* -------------------------------------------------------------------	*/  

-- 主処理用カーソル定義
BEGIN
DECLARE clngBCCode CURSOR  FOR

	--対象レコード取得
	SELECT 物流ｾﾝﾀｰCD
	  FROM M_物流ｾﾝﾀｰ
	 WHERE 仕入先CD = @taisyoShiiresakiCd
	   AND ﾊﾞｯﾁ起動日時 <> ''
	   AND ﾊﾞｯﾁ終了日時 = ''
	   AND DATEDIFF(hh, 最終集計日時, replace(CONVERT([varchar],getdate(),(120)),'-','/')) > @compareTime

	--カーソルのオープン
	OPEN clngBCCode

	--レコードデータの読み込み
	FETCH NEXT FROM clngBCCode
	INTO @numBCCode

	--取得レコード数分繰り返す
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		--トランザクション
		BEGIN TRANSACTION	

		--M_物流センターの最終集計日時を30分戻し、開始日時をクリアする
		UPDATE M_物流ｾﾝﾀｰ
		   SET 最終集計日時 = replace(CONVERT([varchar],DATEADD(n, -30, 最終集計日時),(120)),'-','/')
		     , ﾊﾞｯﾁ起動日時 = ''
		 WHERE 仕入先CD = @taisyoShiiresakiCd
		   AND 物流ｾﾝﾀｰCD = @numBCCode

		--L_ﾒｰﾙFへ結果を登録
                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('PG_理論', 'err-aspit@cosmicb.co.jp', 0,  '～ 理論在庫タスク異常終了 ～', 0)

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('PG_理論', 'err-aspit@cosmicb.co.jp', 1,  '理論在庫処理(イートアンド)のタスクが正常に終了していなかったためリカバリーを実施しました。', 0)

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('PG_理論', 'err-aspit@cosmicb.co.jp', 2,  '仕入先CD(' + CONVERT([varchar],@taisyoShiiresakiCd) + ')、物流センターCD(' + CONVERT([varchar],@numBCCode) + ') のリカバリーを実施しました。', 0)

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('PG_理論', 'err-aspit@cosmicb.co.jp', 99999,  '次タスクにて再処理されます。念のためログを確認してください。。', 0)

		--コミット
		COMMIT TRANSACTION

		--次レコードの読み込み
		FETCH NEXT FROM clngBCCode 
		INTO @numBCCode

	END

	/* カーソルを閉じる */
	CLOSE clngBCCode
		
	/* カーソルを削除 */
	DEALLOCATE clngBCCode

END


GO
