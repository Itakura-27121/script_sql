if exists (select * from sysobjects where id = object_id('PH_入出荷予定伝票不正データメール送信') and sysstat & 0xf = 4)
	drop procedure PH_入出荷予定伝票不正データメール送信
GO

CREATE  PROCEDURE PH_入出荷予定伝票不正データメール送信
	@varHatchuDate		varchar(10)		/* 発注日 */
	,@varShimeTime		varchar(5)		/* 締時間 */
	,@varUpdateDate		varchar(19)		/* 更新日付*/
	,@varProcessId		varchar(10)		/* ﾌﾟﾛｾｽID */

AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		: PH_入出荷予定伝票不正データメール送信
■	版数		: 1
■	機能概要	: 発注締不正データ存在時Ｌ_メールFに登録する
■	引数		: varHatchuDate : 発注日
■              : varShimeTime  : 締時間
■              : varUpdateDate	: 更新日付
■              : varProcessId 	: ﾌﾟﾛｾｽID
■	戻り値		: 無し
■	備考		: 参照：PH_発注締不正データメール送信.sql
■	更新履歴	: Rev 15.1.30 	新規作成 by 森川
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @numCnt	numeric(8,0)					--行番号
DECLARE @numKigyoCode	numeric(8,0)			--企業CD
DECLARE @varKigyoName	varchar(50)				--企業名称
DECLARE @numKigyoDenpyoNumber	numeric(9,0)	--企業伝票番号
DECLARE @varMessage		varchar(100)			--エラーメッセージ

DECLARE @intError		int						--エラーコード


BEGIN
/* ---------------------------------------- */  
/* L_ﾒｰﾙＦへの登録対象企業情報取得          */
/* ---------------------------------------- */  
	-- 対象データ取得
	DECLARE csrErrDenpyoList CURSOR FOR 
	SELECT
		 [企業CD]
		,[企業名称]
		,[企業伝票番号]
	FROM [TMP_入出荷予定伝票HF]
	WHERE EXISTS (
		SELECT * 
		FROM [H_締対象店舗F]
		WHERE [H_締対象店舗F].[発注日] = @varHatchuDate
	  	  AND [H_締対象店舗F].[締時間] = @varShimeTime
	  	  AND [H_締対象店舗F].[更新日付] = @varUpdateDate
	  	  AND [H_締対象店舗F].[起動区分] = 1
	  	  AND [H_締対象店舗F].[ﾌﾟﾛｾｽID] = @varProcessId
	  	  AND [H_締対象店舗F].[処理ﾌﾗｸﾞ] = 9
	  	  AND [H_締対象店舗F].[仕入先CD] = [TMP_入出荷予定伝票HF].[仕入先CD]
	  	  AND [H_締対象店舗F].[営業所CD] = [TMP_入出荷予定伝票HF].[仕入先営業所CD]
	  	  AND [H_締対象店舗F].[企業CD] = [TMP_入出荷予定伝票HF].[企業CD]
	  	  AND [H_締対象店舗F].[締時間] = [TMP_入出荷予定伝票HF].[締時間]
	  	  )
	  AND ISNULL([TMP_入出荷予定伝票HF].[科目CD], 0) = 0
	  
	UNION SELECT 
		 [WS_入出荷予定伝票HF].[企業CD]
		,[M_企業].[企業名称]
		,[WS_入出荷予定伝票HF].[企業伝票番号]
	FROM [WS_入出荷予定伝票HF]
	INNER JOIN [M_企業]
	ON [M_企業].[企業CD] = [WS_入出荷予定伝票HF].[企業CD]
	WHERE EXISTS (
		SELECT * 
		FROM [H_締対象店舗F]
		WHERE [H_締対象店舗F].[発注日] = @varHatchuDate
	  	  AND [H_締対象店舗F].[締時間] = @varShimeTime
	  	  AND [H_締対象店舗F].[更新日付] = @varUpdateDate
	  	  AND [H_締対象店舗F].[起動区分] = 1
	  	  AND [H_締対象店舗F].[ﾌﾟﾛｾｽID] = @varProcessId
	  	  AND [H_締対象店舗F].[処理ﾌﾗｸﾞ] = 9
	  	  AND [H_締対象店舗F].[仕入先CD] = [WS_入出荷予定伝票HF].[仕入先CD]
	  	  AND [H_締対象店舗F].[営業所CD] = [WS_入出荷予定伝票HF].[仕入先営業所CD]
	  	  AND [H_締対象店舗F].[企業CD] = [WS_入出荷予定伝票HF].[企業CD]
	  	  )
	  AND ISNULL([WS_入出荷予定伝票HF].[科目CD], 0) = 0
	  
	UNION SELECT 
		 [企業CD]
		,[企業名称]
		,[企業伝票番号]
	FROM [TMP_入出荷予定伝票_即受追加HF]
	WHERE EXISTS (
		SELECT * 
		FROM [H_締対象店舗F]
		WHERE [H_締対象店舗F].[発注日] = @varHatchuDate
	  	  AND [H_締対象店舗F].[締時間] = @varShimeTime
	  	  AND [H_締対象店舗F].[更新日付] = @varUpdateDate
	  	  AND [H_締対象店舗F].[起動区分] = 1
	  	  AND [H_締対象店舗F].[ﾌﾟﾛｾｽID] = @varProcessId
	  	  AND [H_締対象店舗F].[処理ﾌﾗｸﾞ] = 9
	  	  AND [H_締対象店舗F].[仕入先CD] = [TMP_入出荷予定伝票_即受追加HF].[仕入先CD]
	  	  AND [H_締対象店舗F].[営業所CD] = [TMP_入出荷予定伝票_即受追加HF].[仕入先営業所CD]
	  	  AND [H_締対象店舗F].[企業CD] = [TMP_入出荷予定伝票_即受追加HF].[企業CD]
	  	  )
	  AND [TMP_入出荷予定伝票_即受追加HF].[科目CD] = 0
	  AND [TMP_入出荷予定伝票_即受追加HF].[FTP処理ﾌﾗｸﾞ] = 1
	  AND [TMP_入出荷予定伝票_即受追加HF].[更新日付] = @varUpdateDate
	ORDER BY [企業CD],[企業伝票番号]
	  
	
	/* カーソルのオープン */
	OPEN csrErrDenpyoList	
	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrErrDenpyoList
		INTO @numKigyoCode
			,@varKigyoName
			,@numKigyoDenpyoNumber
	
	/* 対象ﾃﾞｰﾀがある場合のみ処理 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		/* ---------------------------------------- */  
		/* L_ﾒｰﾙＦへの登録処理                      */
		/* ---------------------------------------- */  
	    --トランザクション
	    BEGIN TRANSACTION	

	        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	        VALUES ('GHP300', 'err-aspit@cosmicb.co.jp', 0,  '～FTPデータ作成で警告データ有 ～', 0)
	        --エラーチェック
			SET @intError = @@error
	        IF @@error <> 0 GOTO Error_RollBack

	        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	        VALUES ('GHP300', 'err-aspit@cosmicb.co.jp', 1,  '下記伝票の科目CDが未設定です。(企業名称(企業CD) ：企業伝票番号)', 0)
	        --エラーチェック
			SET @intError = @@error
	        IF @@error <> 0 GOTO Error_RollBack
	        
	        --行番号のセット
	        SET @numCnt = 1
	        
			/* 取得件数分繰り返す */
			WHILE @@FETCH_STATUS <> -1
			BEGIN
				
				--行番号のセット
				SET @numCnt=@numCnt+1
				--エラーメッセージのセット
				SET @varMessage = @varKigyoName + '(' +  CONVERT(varchar,@numKigyoCode,8) + ') ：' + CONVERT(varchar,@numKigyoDenpyoNumber,9)

		        INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
		        VALUES ('GHP300', 'err-aspit@cosmicb.co.jp', @numCnt, @varMessage , 0)
		        --エラーチェック
				SET @intError = @@error
		        IF @@error <> 0 GOTO Error_RollBack
	       
		        /* レコードデータの読込み */
				FETCH NEXT FROM csrErrDenpyoList
					INTO @numKigyoCode
						,@varKigyoName
						,@numKigyoDenpyoNumber
	    	END
	    	
	    	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
	        VALUES ('GHP300', 'err-aspit@cosmicb.co.jp', 99999,  '', 0)
	        --エラーチェック
			SET @intError = @@error
	        IF @@error <> 0 GOTO Error_RollBack
	    
	     --コミット
	     COMMIT TRANSACTION
	END
	
	/* カーソルを閉じる */
	Close csrErrDenpyoList
		
	/* カーソルを削除 */
	DEALLOCATE csrErrDenpyoList

END

/*------------------*/
/*     正常終了     */
/*------------------*/
RETURN 0



/*------------------*/
/*     異常終了     */
/*------------------*/
Error_RollBack:
ROLLBACK TRANSACTION	/* ロールバック */
RETURN @intError


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

