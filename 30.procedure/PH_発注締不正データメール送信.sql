
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PH_発注締不正データメール送信]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[PH_発注締不正データメール送信]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE  PROCEDURE [dbo].[PH_発注締不正データメール送信]

AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		: PH_発注締不正データメール送信
■	版数		: 1
■	機能概要	: 発注締不正データ存在時Ｌ_メールFに登録する
■	引数		: 無し
■	戻り値		: 無し
■	備考		:
■	更新履歴	: Rev 13.11.15 	新規作成 by 田坂
■				: Rev 17.8.4 	納品日抽出条件をシステム日付に変更 by 鈴木
■				: Rev 18.5.30   【保守対応】with(nolock) 追加   by tamura
■				: Rev 19.11.29  【保守対応】（暫定）即受で２重受注の恐れがあるデータ抽出 ※恒久対応が終わったら削除  by 鈴木
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/

DECLARE @numCnt	numeric(8,0)		--異常レコード数

DECLARE @errcd		int			--エラーコード


BEGIN
/* ---------------------------------------- */  
/* L_ﾒｰﾙＦへの登録対象企業情報取得          */
/* ---------------------------------------- */  
	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録対象レコード存在チェック  */
	/* ---------------------------------------- */ 
		SET @numCnt = 0

		select @numCnt  = COUNT(*)
		      from H_発注F with(nolock) where 締日時 is null and 発注締フラグ=1 and 納品日 >= Convert(varchar, DATEADD(day, -1, GETDATE()) ,111)
		
		IF @numCnt > 0
		BEGIN

        /* ---------------------------------------- */  
        /* L_ﾒｰﾙＦへの登録処理                      */
        /* ---------------------------------------- */  
            --トランザクション
            BEGIN TRANSACTION	

            /* ---------------------------------------- */  
            /* ①タイトル部レコード登録                 */
            /* ---------------------------------------- */  
                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 0,  '～発注締不正データメール送信異常終了 ～', 0)

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 1,  '即時サーバ確認してください！', 0)

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 99999,  '即時サーバ確認してください！', 0)


            --コミット
            COMMIT TRANSACTION
		END

	/* ---------------------------------------- */  
	/* （暫定）即受で２重受注の恐れがあるデータ抽出  */
	/* ---------------------------------------- */ 
		SET @numCnt = 0

		select @numCnt  = COUNT(*)
                     FROM TMP_入出荷予定伝票_即受追加HF WITH(NOLOCK)
                     WHERE FTP処理ﾌﾗｸﾞ = 0
AND EXISTS (
SELECT 企業CD, 仕入先CD, MAX(処理終了時間)
FROM TMP_H_締対象店舗F WITH(NOLOCK)
GROUP BY 企業CD, 仕入先CD
HAVING TMP_H_締対象店舗F.企業CD = TMP_入出荷予定伝票_即受追加HF.企業CD
AND TMP_H_締対象店舗F.仕入先CD = TMP_入出荷予定伝票_即受追加HF.仕入先CD
AND MAX(処理終了時間) >= TMP_入出荷予定伝票_即受追加HF.作成日時
)
		
		IF @numCnt > 0
		BEGIN

        /* ---------------------------------------- */  
        /* L_ﾒｰﾙＦへの登録処理                      */
        /* ---------------------------------------- */  
            --トランザクション
            BEGIN TRANSACTION	

            /* ---------------------------------------- */  
            /* ①タイトル部レコード登録                 */
            /* ---------------------------------------- */  
                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 0,  '～発注締不正データメール送信異常終了 ～', 0)

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 1,  '即受で２重受注の恐れがあるデータを抽出しました', 0)

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 99999,  '即受で２重受注の恐れがあるデータを抽出しました', 0)

            --コミット
            COMMIT TRANSACTION
		END

END




GO


