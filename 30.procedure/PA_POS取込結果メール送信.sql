SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PA_POS取込結果メール送信
GO

CREATE  PROCEDURE PA_POS取込結果メール送信

AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		: PA_POS取込結果メール送信
■	版数		: 1
■	機能概要	: POSデータ取得･取込み結果をＬ_メールFに登録する
■	引数		: 無し
■	戻り値		: 無し
■	備考		:
■	更新履歴	: Rev 13.7.11 	新規作成 by 土井
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*  定  義          */
/*------------------*/
DECLARE @agstrQuery	varchar(1000)		--SQL文字列

DECLARE @numKigyoCnt	numeric(8,0)		--対象企業レコード数
DECLARE @numKigyoCd	numeric(8,0)		--企業CD
DECLARE @varKigyoName	varchar(50)		--企業名称
DECLARE @varMailAddress	varchar(50)		--メールアドレス
DECLARE @varProgramID	varchar(10)		--プログラムID
DECLARE @varProgramName	varchar(50)		--プログラム名

DECLARE @numGetCnt	numeric(8,0)		--取得結果レコード数
DECLARE @numTenpoCd	numeric(8,0)		--店舗CD
DECLARE @varTenpoName	varchar(50)		--店舗名称
DECLARE @varUriageDate	varchar(10)		--売上日
DECLARE @varGetDatetime	varchar(19)		--取得日時
DECLARE @varFileName	varchar(50)		--ファイル名
DECLARE @varSyoriStatus	varchar(50)		--処理ステータス

DECLARE @numSetCnt	numeric(8,0)		--取込結果レコード数
DECLARE @varSetDatetime	varchar(19)		--取込日時
DECLARE @numSetKekka	numeric(2,0)		--取込結果
DECLARE @varBiko	varchar(100)		--備考

DECLARE @numIndex1	numeric(8,0)		--企業データループカウント
DECLARE @numIndex2	numeric(8,0)		--取得結果データループカウント
DECLARE @numIndex3	numeric(8,0)		--取込結果データループカウント
DECLARE @numGetCount	numeric(8,0)		--L_POS取得結果Fのレコード数
DECLARE @numSetCount	numeric(8,0)		--L_POS取込結果Fのレコード数

DECLARE @errcd		int			--エラーコード

/* ---------------------------------------- */  
/* L_ﾒｰﾙＦへの登録対象企業情報取得          */
/* ---------------------------------------- */  

-- 主処理用カーソル定義
BEGIN
DECLARE clngKigyoCode CURSOR  FOR
	--対象レコード取得
	SELECT 
		    M_売上ﾃﾞｰﾀ取込管理.企業CD
		  , M_企業.企業名称
		  , M_売上ﾃﾞｰﾀ取込管理.個別結果送信ﾒｰﾙｱﾄﾞﾚｽ
		  , (CASE M_売上ﾃﾞｰﾀ取込管理.POS種別 WHEN 0 THEN 'GAP620' WHEN 1 THEN 'TAP890' WHEN 5 THEN 'GAP800' WHEN 6 THEN 'GAP780' WHEN 7 THEN 'TAP880' WHEN 8 THEN 'TAP950' WHEN 9 THEN 'TAP960' WHEN 10 THEN 'TAP860' ELSE 'POS' END)
		  , (CASE M_売上ﾃﾞｰﾀ取込管理.POS種別 WHEN 0 THEN 'TEC' WHEN 1 THEN 'NEC' WHEN 5 THEN 'シャープ' WHEN 6 THEN 'フードアドレス' WHEN 7 THEN 'Delious' WHEN 8 THEN 'カシオBT-4000' WHEN 9 THEN 'NEC StoreBaseACT' WHEN 10 THEN 'ASPIT標準' ELSE 'その他POS' END)
	 FROM 
			M_売上ﾃﾞｰﾀ取込管理 
			INNER JOIN M_企業 ON (M_売上ﾃﾞｰﾀ取込管理.企業CD=M_企業.企業CD)
	WHERE 
			ISNULL(個別結果送信ﾒｰﾙｱﾄﾞﾚｽ,'') <> ''

	--エラー判別処理
	select @errcd = @@error
	IF @errcd <> 0 GOTO Error_Proc

	--カーソルのオープン
	OPEN clngKigyoCode

	--レコードデータの読み込み
	FETCH NEXT FROM clngKigyoCode
	INTO @numKigyoCd,@varKigyoName,@varMailAddress,@varProgramID,@varProgramName

	--取得レコード数分繰り返す
	WHILE @@FETCH_STATUS <> -1
	BEGIN

	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録対象レコード存在チェック  */
	/* ---------------------------------------- */ 
		SET @numGetCnt = 0
		SET @numSetCnt = 0

		-- L_POS取得結果Fレコード取得
		SELECT @numGetCnt = COUNT(L_POS取得結果F.店舗CD)
	          FROM L_POS取得結果F 
		 WHERE L_POS取得結果F.企業CD = @numKigyoCd
		   AND 結果送信済ﾌﾗｸﾞ = 0

		-- L_POS取込結果Fレコード取得
		SELECT @numSetCnt = COUNT(L_POS取込結果F.店舗CD)
	          FROM L_POS取込結果F 
		 WHERE L_POS取込結果F.企業CD = @numKigyoCd
		   AND 送信済ﾌﾗｸﾞ = 0
		
		IF @numGetCnt + @numSetCnt <= 0
		BEGIN
			--レコードデータの読み込み
			FETCH NEXT FROM clngKigyoCode
			INTO @numKigyoCd,@varKigyoName,@varMailAddress,@varProgramID,@varProgramName
		END
		IF @numGetCnt + @numSetCnt > 0
		BEGIN

	/* ---------------------------------------- */  
	/* L_ﾒｰﾙＦへの登録処理                      */
	/* ---------------------------------------- */  
		--トランザクション
		BEGIN TRANSACTION	

		/* ---------------------------------------- */  
		/* ①タイトル部レコード登録                 */
		/* ---------------------------------------- */  
		IF @numGetCnt + @numSetCnt > 0
		BEGIN
			INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
			VALUES (@varProgramID, @varMailAddress, 0, @varKigyoName, '～ ' + @varProgramName + ' 売上データ取込処理結果報告 ～', 0)

			--エラー判別処理
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc
		END


		/* ---------------------------------------- */  
		/* ② L_POS取得結果F情報を登録              */
		/* ---------------------------------------- */  
		BEGIN
			-- ファイル取得結果用カーソル定義
			DECLARE cstrFileName CURSOR  FOR

			-- L_POS取得結果Fレコード取得
			SELECT L_POS取得結果F.店舗CD
			     , ISNULL(店舗名称, '該当店舗無し')
			     , 売上日
			     , 取得日時
			     , ﾌｧｲﾙﾊﾟｽ
			     , ISNULL(備考, 'ファイル取得処理まで完了') 
		          FROM L_POS取得結果F 
			  LEFT JOIN M_店舗 ON (L_POS取得結果F.企業CD=M_店舗.企業CD AND L_POS取得結果F.店舗CD=M_店舗.店舗CD)
			 WHERE L_POS取得結果F.企業CD = @numKigyoCd
			   AND 結果送信済ﾌﾗｸﾞ = 0
		
			--エラー判別処理
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--カーソルのオープン
			OPEN cstrFileName

			--レコードデータの読み込み
			FETCH NEXT FROM cstrFileName
			INTO @numTenpoCd,@varTenpoName,@varUriageDate,@varGetDatetime,@varFileName,@varSyoriStatus

			--取得レコード数分繰り返す
			SET @numIndex2 = 0
			WHILE @@FETCH_STATUS <> -1
			BEGIN
					--初回時
					IF @numIndex2 = 0
					BEGIN
						SET @numIndex2 = @numIndex2 + 1
						--L_ﾒｰﾙF登録
						INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
						VALUES (@varProgramID, @varMailAddress, @numIndex2, @varKigyoName, '《ファイル取得結果》', 0)

						--エラー判別処理
						select @errcd = @@error
						IF @errcd <> 0 GOTO Error_Proc
					END

					--インデックスカウントアップ
					SET @numIndex2 = @numIndex2 + 1

					INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
					VALUES (@varProgramID, @varMailAddress, @numIndex2, @varKigyoName, convert(varchar,@numTenpoCd)+'：'+@varTenpoName+'  [取得日時]：'+@varGetDatetime+' [処理結果]：'+@varSyoriStatus +'（'+@varFileName+'）', 0)

					--エラー判別処理
					select @errcd = @@error
					IF @errcd <> 0 GOTO Error_Proc

					--次レコードの読み込み
					FETCH NEXT FROM cstrFileName
					INTO @numTenpoCd,@varTenpoName,@varUriageDate,@varGetDatetime,@varFileName,@varSyoriStatus

				END

			/* カーソルを閉じる */
			CLOSE cstrFileName
		
			/* カーソルを削除 */
			DEALLOCATE cstrFileName

			/* 結果送信済みフラグを更新 */
			UPDATE L_POS取得結果F 
			   SET 結果送信済ﾌﾗｸﾞ = 1
			 WHERE L_POS取得結果F.企業CD = @numKigyoCd
			   AND 結果送信済ﾌﾗｸﾞ = 0

			--エラー判別処理
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

		END


		/* ---------------------------------------- */  
		/* ③ L_POS取込結果F情報を登録              */
		/* ---------------------------------------- */  
		BEGIN
			-- ファイル取得結果用カーソル定義
			DECLARE cstrTorikomi CURSOR  FOR

			-- L_POS取込結果Fレコード取得
			SELECT L_POS取込結果F.店舗CD
				 , ISNULL(店舗名称, '不明')
			     , 売上日
				 , 取込日時
				 , 取込結果
				 , 備考 
		      FROM L_POS取込結果F 
				   LEFT JOIN M_店舗 ON (L_POS取込結果F.企業CD=M_店舗.企業CD AND L_POS取込結果F.店舗CD=M_店舗.店舗CD)
			 WHERE L_POS取込結果F.企業CD = @numKigyoCd
			   AND 送信済ﾌﾗｸﾞ = 0
		
			--エラー判別処理
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--カーソルのオープン
			OPEN cstrTorikomi

			--レコードデータの読み込み
			FETCH NEXT FROM cstrTorikomi
			INTO @numTenpoCd,@varTenpoName,@varUriageDate,@varSetDatetime,@numSetKekka,@varBiko

			--取得レコード数分繰り返す
			SET @numIndex3 = @numIndex2
			WHILE @@FETCH_STATUS <> -1
				BEGIN
					--初回時
					IF @numIndex3 = @numIndex2
					BEGIN
						SET @numIndex3 = @numIndex3 + 1
						--L_ﾒｰﾙF登録
						INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
						VALUES (@varProgramID, @varMailAddress, @numIndex3, @varKigyoName, '《売上データ取込結果》', 0)

						--エラー判別処理
						select @errcd = @@error
						IF @errcd <> 0 GOTO Error_Proc
					END

					--インデックスカウントアップ
					SET @numIndex3 = @numIndex3 + 1 

					--L_ﾒｰﾙFへ登録
					INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
					VALUES (@varProgramID, @varMailAddress, @numIndex3, @varKigyoName, convert(varchar,@numTenpoCd)+'：'+@varTenpoName+'  [売上日]：'+@varUriageDate+'  [取込日時]：'+@varSetDatetime+'  [処理結果]：('+convert(varchar,@numSetKekka)+')'+@varBiko, 0)
				
					--エラー判別処理
					select @errcd = @@error
					IF @errcd <> 0 GOTO Error_Proc
					
					--次レコードの読み込み
					FETCH NEXT FROM cstrTorikomi
					INTO @numTenpoCd,@varTenpoName,@varUriageDate,@varSetDatetime,@numSetKekka,@varBiko

				END

			/* カーソルを閉じる */
			CLOSE cstrTorikomi
		
			/* カーソルを削除 */
			DEALLOCATE cstrTorikomi

			/* 送信済みフラグ更新 */
			UPDATE L_POS取込結果F
		       SET 送信済ﾌﾗｸﾞ = 1 
			 WHERE L_POS取込結果F.企業CD = @numKigyoCd
			   AND 送信済ﾌﾗｸﾞ = 0

			--エラー判別処理
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

		END

		/* ---------------------------------------- */  
		/* ④フッタ部レコード登録                   */
		/* ---------------------------------------- */  
		IF @numGetCnt + @numSetCnt > 0
		BEGIN
			INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
			VALUES (@varProgramID, @varMailAddress, 99999, @varKigyoName, @varProgramName + ' 売上データ取込処理結果報告終了', 0)

			--エラー判別処理
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc
		END

			--コミット
			COMMIT TRANSACTION

			--次レコードの読み込み
			FETCH NEXT FROM clngKigyoCode
			INTO @numKigyoCd,@varKigyoName,@varMailAddress,@varProgramID,@varProgramName

		END
	END

	/* カーソルを閉じる */
	CLOSE clngKigyoCode
		
	/* カーソルを削除 */
	DEALLOCATE clngKigyoCode
END


RETURN 0

/* エラー時処理 */
Error_Proc:

/*
	set @msg = '「PA_POS取込結果メール送信」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd as varchar) + ']'
	set @msg = @msg + '企業名称=[' + cast(@varKigyoName as varchar) + ']'
	set @msg = @msg + 'メールアドレス=[' + cast(@varMailAddress as varchar) + ']'
*/

	--ロールバック
	ROLLBACK TRANSACTION
	
	RETURN 1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

