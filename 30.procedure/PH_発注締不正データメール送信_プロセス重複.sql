IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[PH_発注締不正データメール送信_プロセス重複]') AND type in (N'P', N'PC'))
DROP PROCEDURE [dbo].[PH_発注締不正データメール送信_プロセス重複]
GO


SET ANSI_NULLS OFF
GO

SET QUOTED_IDENTIFIER OFF
GO



CREATE  PROCEDURE [dbo].[PH_発注締不正データメール送信_プロセス重複]

AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		: PH_発注締不正データメール送信(プロセス重複)
■	機能概要	: 発注締不正データ存在時(プロセス重複)、H_配送変更Fの登録/更新およびL_メールFに登録する
■	引数		: 無し
■	戻り値		: 無し
■	備考		:
■	更新履歴	: Rev 16.1.19 	新規作成 by tamura
■				: Rev 16.1.28 	H_配送変更F登録処理追加、エラー詳細追加   by tamura
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @numKigyoCd	 	 	numeric(8,0)				/* 企業CD */
DECLARE @numTenpoCd	 	 	numeric(4,0)				/* 店舗CD */
DECLARE @numShiiresakiCd 	numeric(8,0)				/* 仕入先CD */
DECLARE @numEigyosyoCd 	 	numeric(4,0)				/* 営業所CD */
DECLARE @numHaisoCd	 	 	numeric(4,0)				/* 配送パターンCD */
DECLARE @varProcId	 	 	varchar(10)					/* プロセスID */
DECLARE @varHacchubi 	 	varchar(10)					/* 発注日 */
DECLARE @varShimeTime 	 	varchar(5)					/* 締時間 */
DECLARE @varUserId	 	 	varchar(8)					/* ﾕｰｻﾞID */
DECLARE @varUpdateTime 	 	varchar(19)					/* 更新時間 */
DECLARE @numColCnt			numeric(4,0)				/* L_メール用行カウント */
DECLARE @numBeforeKigyoCd	 	numeric(8,0)			/* 前企業CD */
DECLARE @numBeforeShiiresakiCd 	numeric(8,0)			/* 前仕入先CD */
DECLARE @numCnt	numeric(8,0)							/* H_配送変更Fの登録チェック用 */

SET NoCount ON

BEGIN
/* ---------------------------------------- */  
/* L_ﾒｰﾙＦへの登録対象企業情報取得          */
/* ---------------------------------------- */  
	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録対象レコード存在チェック  */
	/* ---------------------------------------- */ 		
		
		DECLARE csrShimeJyunbi CURSOR FOR
		
		SELECT 仕入先CD,営業所CD,配送ﾊﾟﾀｰﾝCD,企業CD,店舗CD,ﾌﾟﾛｾｽID,発注日,締時間,ﾕｰｻﾞID,更新日付
		FROM H_締準備F
		where exists (
		select *
		from (SELECT 発注日, 締時間, 企業CD
		FROM H_締準備F
		GROUP BY 発注日, 締時間, 企業CD
		having MIN(ﾌﾟﾛｾｽID) <> MAX(ﾌﾟﾛｾｽID)) wk
		WHERE wk.発注日 = H_締準備F.発注日
		AND wk.締時間 = H_締準備F.締時間
		AND wk.企業CD = H_締準備F.企業CD 
		)and not exists (
		SELECT *
		FROM H_締対象日付F
		WHERE H_締対象日付F.発注日 = H_締準備F.発注日
		AND H_締対象日付F.締時間 = H_締準備F.締時間
		AND H_締対象日付F.企業CD = H_締準備F.企業CD
		AND H_締対象日付F.店舗CD = H_締準備F.店舗CD
		AND H_締対象日付F.仕入先CD = H_締準備F.仕入先CD
		AND H_締対象日付F.営業所CD = H_締準備F.営業所CD
		AND H_締対象日付F.配送ﾊﾟﾀｰﾝCD = H_締準備F.配送ﾊﾟﾀｰﾝCD
		) and exists (
		SELECT *
		FROM H_発注予定F
		WHERE H_発注予定F.企業CD = H_締準備F.企業CD
		AND H_発注予定F.店舗CD = H_締準備F.店舗CD
		AND H_発注予定F.仕入先CD = H_締準備F.仕入先CD
		AND H_発注予定F.営業所CD = H_締準備F.営業所CD
		AND H_発注予定F.配送ﾊﾟﾀｰﾝCD = H_締準備F.配送ﾊﾟﾀｰﾝCD
		AND H_発注予定F.発注日 = ''
		)
		ORDER BY 仕入先CD,営業所CD,配送ﾊﾟﾀｰﾝCD,企業CD,店舗CD

		IF @@error<>0 GOTO Error_RollBack
		
        /* ---------------------------------------- */  
        /* L_ﾒｰﾙＦへの登録処理                      */
        /* ---------------------------------------- */  
		SET @numBeforeKigyoCd 		= 0
		SET @numBeforeShiiresakiCd 	= 0
		
		/* カーソルを開く */
		OPEN csrShimeJyunbi
        --トランザクション
        BEGIN TRANSACTION	
			/* レコードデータの読込 */
			FETCH NEXT FROM csrShimeJyunbi INTO
				    @numShiiresakiCd,@numEigyosyoCd,@numHaisoCd
				   ,@numKigyoCd,@numTenpoCd,@varProcId,@varHacchubi,@varShimeTime
				   ,@varUserId,@varUpdateTime
			/* データなしの場合は、処理をスルー */
			IF @numKigyoCd IS NOT NULL
			BEGIN
				SET @numCnt 	= 0   
				SET @numColCnt 	= 2
				
	            /* ---------------------------------------- */  
	            /* ①タイトル部レコード登録                 */
	            /* ---------------------------------------- */
                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 0,  '～発注締不正データメール送信異常終了_プロセス重複 ～', 0)

				IF @@error<>0 GOTO Error_RollBack

                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 1,  'H_配送変更F登録処理開始', 0)

				IF @@error<>0 GOTO Error_RollBack

	            /* ---------------------------------------- */  
	            /* ②明細部レコード登録                     */
	            /* ---------------------------------------- */
				/* カーソルステータスが0になるまで */
				WHILE @@FETCH_STATUS=0
				BEGIN
					IF @numBeforeShiiresakiCd <> @numShiiresakiCd or @numBeforeKigyoCd <> @numKigyoCd
					BEGIN
						/* 仕入先 OR 企業 ブレイク時 H_配送変更F に登録/更新 */
						SELECT @numCnt = COUNT(*)
						FROM H_配送変更F
						WHERE 仕入先CD = @numShiiresakiCd
						AND   企業CD   = @numKigyoCd
						
						IF @@error<>0 GOTO Error_RollBack
						
						IF @numCnt > 0
							BEGIN
						        /* ---------------------------------------- */  
						        /* H_配送変更F への更新処理                 */
						        /* ---------------------------------------- */  
								UPDATE H_配送変更F 
								SET ﾕｰｻﾞID   = 'ADMIN'
								   ,更新日付 = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
								WHERE 仕入先CD = @numShiiresakiCd
								AND   企業CD   = @numKigyoCd
								
							END
						ELSE
							BEGIN
						        /* ---------------------------------------- */  
						        /* H_配送変更F への登録処理                 */
						        /* ---------------------------------------- */  
								INSERT INTO H_配送変更F 
								VALUES (@numShiiresakiCd,@numKigyoCd,'ADMIN',REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'))
								
							END
							
						IF @@error<>0 GOTO Error_RollBack						
						
						SET @numBeforeShiiresakiCd 	= @numShiiresakiCd
						SET @numBeforeKigyoCd 		= @numKigyoCd
					END

	                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', @numColCnt,  ' 仕入先CD:' + CONVERT(varchar, @numShiiresakiCd) + ' 営業所CD:' + CONVERT(varchar, @numEigyosyoCd) + ' 配送ﾊﾟﾀｰﾝCD:' + CONVERT(varchar, @numHaisoCd) + '企業CD:' + CONVERT(varchar, @numKigyoCd) + ' 店舗CD:' + CONVERT(varchar, @numTenpoCd) + ' ﾌﾟﾛｾｽID:' + @varProcId + ' 発注日:' + @varHacchubi + ' 締時間:' + @varShimeTime + ' ﾕｰｻﾞID:' + @varUserId + ' 更新日付:' + @varUpdateTime, 0)
					
					IF @@error<>0 GOTO Error_RollBack
					
					SET @numColCnt 				= @numColCnt + 1
					FETCH NEXT FROM csrShimeJyunbi INTO
						    @numShiiresakiCd,@numEigyosyoCd,@numHaisoCd
						   ,@numKigyoCd,@numTenpoCd,@varProcId,@varHacchubi,@varShimeTime
						   ,@varUserId,@varUpdateTime
						   
				END
	            /* ---------------------------------------- */  
	            /* ③フッター部レコード登録                     */
	            /* ---------------------------------------- */
                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 99999,  'H_配送変更Fへの登録成功しました！', 0)
                
				IF @@error<>0 GOTO Error_RollBack

            END
        --コミット
        COMMIT TRANSACTION

		/* カーソルを閉じる */
		Close csrShimeJyunbi
		/* カーソルを削除 */
		DEALLOCATE csrShimeJyunbi

END

RETURN 0

/* エラー時処理 */
Error_RollBack:
	IF @@TRANCOUNT>0
	ROLLBACK TRANSACTION	
    --トランザクション
    BEGIN TRANSACTION	
            INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
            VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 0,  '～発注締不正データメール送信異常終了_プロセス重複 ～', 0)
            INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
            VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 1,  'データチェックまたはH_配送変更Fの登録／更新処理でエラーが発生しました！', 0)
            INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
            VALUES ('ZZZ999', 'err-aspit@cosmicb.co.jp', 99999,  '即時サーバ確認してください！', 0)
    --コミット
    COMMIT TRANSACTION
	RETURN 1






GO


