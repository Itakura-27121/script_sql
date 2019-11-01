if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_POS取込エラー通知]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_POS取込エラー通知]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PA_POS取込エラー通知
AS
/************************************************************************
 *  オブジェクト: [PA_POS取込エラー通知]
 *  機能概要    : POS再取込指示FからL_ﾒｰﾙF用のデータを作成
 *  引数        : 無し
 *  戻り値      : エラーコード（正常時０）
 *  備考        : 
 *  更新履歴    : Rev 16.10.3   [No.16_012] POS取込エラー時対応改善 by 江崎
 *              : Rev 17.5.19 No.16_100 売上取込エラー改善(NEC)(s-681) 対応 by 藤本
 ************************************************************************/
DECLARE @lngShoriId         numeric(32,0)    /* 処理ID */
DECLARE @intPosKind         numeric(2,0)     /* POS種別 */
DECLARE @strErrString       varchar(200)     /* ｴﾗｰ内容 */
DECLARE @intError           int              /* ｴﾗｰNO */

DECLARE @strMailAddress     varchar(500)     /* ﾒｰﾙｱﾄﾞﾚｽ */
DECLARE @strMailAddressAspitShiten     varchar(500)     /* ﾒｰﾙｱﾄﾞﾚｽ(ASPIT支店) */
DECLARE @strMailAddressSystemG	       varchar(500)     /* ﾒｰﾙｱﾄﾞﾚｽ(ｼｽﾃﾑG) */
DECLARE @numAspitShitenCode numeric(4,0)     /* ASPIT支店CD */
DECLARE @strProgramID       varchar(20)      /* ﾌﾟﾛｸﾞﾗﾑID */
DECLARE @numIndex           numeric(8,0)     /* ﾙｰﾌﾟｶｳﾝﾄ */
DECLARE @strPosName         varchar(50)      /* ﾌｫｰﾏｯﾄ名称 */

DECLARE @intCompPosKind     numeric(2,0)     /* POS種別比較用 */
DECLARE @numCompAspitShitenCode numeric(4,0) /* ASPIT支店CD比較用 */
DECLARE @strNowDate         varchar(19)      /* 現在日時 */

BEGIN
	-- L_ﾒｰﾙFに登録するﾌﾟﾛｸﾞﾗﾑ名(固定)
	SET @strProgramID   = 'PROCEDURE'
	-- 現在日時を取得
	SET @strNowDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/');

	/* ----------------------- */
	/*  ｼｽﾃﾑGﾒｰﾙｱﾄﾞﾚｽを取得    */
	/* ----------------------- */
	SELECT @strMailAddressSystemG = 
           REPLACE ( 
             ( 
              SELECT RTRIM(LTRIM(メールアドレス)) AS [data()] 
                FROM Z_送信メール WITH(NOLOCK)
			   WHERE 送信区分 = 9				
			  FOR XML PATH ('')
             ) , ' ', ','
           )

	--取得結果無しであればreturn 0にて処理終了
	IF ISNULL(@strMailAddressSystemG,'') = '' RETURN 0

	/* ----------------------------------------- */
	/*  ①POS再取込指示Fより処理対象明細を取得   */
	/* ----------------------------------------- */
	DECLARE csrReImportPos CURSOR LOCAL FOR 
	       SELECT  [L_POS再取込指示F].[POS種別]
	              ,ISNULL([MNT_売上ﾃﾞｰﾀ取込ﾌｫｰﾏｯﾄ].[ﾌｫｰﾏｯﾄ名称],'コード =' + CAST([L_POS再取込指示F].[POS種別] AS varchar))
	              ,[L_POS再取込指示F].[処理ID]
	              ,[L_POS再取込指示F].[ｴﾗｰ内容]
				  ,ISNULL([M_企業修正].[ASPIT支店CD],0)
				  ,ISNULL([MNT_ASPIT支店].[ASPIT支店ﾒｰﾙｱﾄﾞﾚｽ],'')
	         FROM  [L_POS再取込指示F] WITH(NOLOCK)
	    LEFT JOIN  [MNT_売上ﾃﾞｰﾀ取込ﾌｫｰﾏｯﾄ] WITH(NOLOCK)
	           ON  [L_POS再取込指示F].[POS種別] = [MNT_売上ﾃﾞｰﾀ取込ﾌｫｰﾏｯﾄ].[POS種別]
		LEFT JOIN  [M_企業修正] WITH(NOLOCK)
		       ON  [L_POS再取込指示F].[取込企業CD]  = [M_企業修正].[企業CD]
		LEFT JOIN  [MNT_ASPIT支店] WITH(NOLOCK)
			   ON  [M_企業修正].[ASPIT支店CD] = [MNT_ASPIT支店].[ASPIT支店CD]
	        WHERE  [L_POS再取込指示F].[ﾒｰﾙ送信ﾌﾗｸﾞ] = 0
	          AND  [L_POS再取込指示F].[取込処理日時] < @strNowDate
	     ORDER BY  [M_企業修正].[ASPIT支店CD]
		          ,[L_POS再取込指示F].[POS種別]
	              ,[L_POS再取込指示F].[処理ID]

	--エラー判別処理
	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_Proc

	--カーソルのオープン
	OPEN csrReImportPos

	--レコードデータの読み込み
	FETCH NEXT FROM csrReImportPos
	INTO @intPosKind
	    ,@strPosName
	    ,@lngShoriId
	    ,@strErrString
		,@numAspitShitenCode
		,@strMailAddressAspitShiten

	--データが存在しない場合、処理を抜ける
	IF @@FETCH_STATUS = -1 RETURN 0

	--①で取得したレコード数分繰り返す
	WHILE @@FETCH_STATUS <> -1
	BEGIN

		--ﾒｰﾙｱﾄﾞﾚｽにはｼｽﾃﾑGﾒｰﾙｱﾄﾞﾚｽを指定
		SET @strMailAddress = @strMailAddressSystemG
		
		--ASPIT支店ﾒｰﾙｱﾄﾞﾚｽが指定されている場合は、送信ﾒｰﾙｱﾄﾞﾚｽ用変数にカンマ区切りで追加
		IF @strMailAddressAspitShiten <> ''
			SET @strMailAddress = @strMailAddress + ',' + @strMailAddressAspitShiten

		--トランザクション
		BEGIN TRANSACTION

			/* ------------------------------------*/
			/*   ②タイトル部・1行目レコード登録   */
			/* ------------------------------------*/
			SET @numIndex = 1
			INSERT INTO [L_ﾒｰﾙF]
				(
				 [ProgramID]
				,[ﾒｰﾙｱﾄﾞﾚｽ]
				,[ﾌｧｲﾙ名]
				,[行番号]
				,[企業名]
				,[営業所名]
				,[ﾒｯｾｰｼﾞ]
				,[送信者ﾌﾗｸﾞ]
				)
				(
				 SELECT
				  @strProgramID
				 ,@strMailAddress
				 ,''
				 ,0
				 ,''
				 ,''
				 ,CASE WHEN @numAspitShitenCode = 0 OR @strMailAddressAspitShiten = ''
				       THEN '（※担当支店未設定）' 
					   ELSE '' 
				  END + '～POS売上データ取込エラー警告～'
				 ,0
				UNION
				 SELECT
				  @strProgramID
				 ,@strMailAddress
				 ,''
				 ,1
				 ,''
				 ,''
				 ,'データ更新処理で以下のエラーが発生しました'
				 ,0
				)

			--エラー判別処理
			SELECT @intError = @@error
			IF @intError <> 0 GOTO Error_Proc

			--比較用POS種別をクリア
			SET @intCompPosKind = NULL

			--比較用ASPIT支店CDに現時点のASPIT支店CDを設定
			SET @numCompAspitShitenCode = @numAspitShitenCode

			--ASPIT支店ﾒｰﾙｱﾄﾞﾚｽが同じ分ループを行う
			WHILE @@FETCH_STATUS <> -1 AND @numAspitShitenCode = @numCompAspitShitenCode 
			BEGIN

				IF @intCompPosKind IS NULL OR @intCompPosKind <> @intPosKind
				BEGIN

					/* ------------------*/
					/*  ③POS種別名登録  */
					/* ------------------*/
					SET @numIndex = @numIndex + 1
					INSERT INTO [L_ﾒｰﾙF]
						(
							[ProgramID]
						,[ﾒｰﾙｱﾄﾞﾚｽ]
						,[ﾌｧｲﾙ名]
						,[行番号]
						,[企業名]
						,[営業所名]
						,[ﾒｯｾｰｼﾞ]
						,[送信者ﾌﾗｸﾞ]
						)
					VALUES
						(
							@strProgramID
							,@strMailAddress
							,''
							,@numIndex
							,''
							,''
							,'≪ＰＯＳ種別：' + @strPosName + '≫'
							,0
						)

						--エラー判別処理
						SELECT @intError = @@error
						IF @intError <> 0 GOTO Error_Proc

					SET @intCompPosKind = @intPosKind
				END

				/* ------------------------*/
				/*   ④明細レコード登録   */
				/* ------------------------*/
				SET @numIndex = @numIndex + 1
				INSERT INTO [L_ﾒｰﾙF]
					(
						[ProgramID]
					,[ﾒｰﾙｱﾄﾞﾚｽ]
					,[ﾌｧｲﾙ名]
					,[行番号]
					,[企業名]
					,[営業所名]
					,[ﾒｯｾｰｼﾞ]
					,[送信者ﾌﾗｸﾞ]
					)
				VALUES
					(
						@strProgramID
						,@strMailAddress
						,''
						,@numIndex
						,''
						,''
						,'＜処理ID：' + CAST(@lngShoriId AS varchar) + '＞' + @strErrString
						,0
					)

				--エラー判別処理
				SELECT @intError = @@error
				IF @intError <> 0 GOTO Error_Proc

				--比較用ASPIT支店CDに今回分ASPIT支店CDを設定
				SET @numCompAspitShitenCode = @numAspitShitenCode

				--次レコードの読み込み
				FETCH NEXT FROM csrReImportPos
				INTO @intPosKind
					,@strPosName
					,@lngShoriId
					,@strErrString
					,@numAspitShitenCode
					,@strMailAddressAspitShiten

			END

			/* ---------------------------*/
			/*   ⑤フッタ部レコード登録   */
			/* ---------------------------*/
			INSERT INTO [L_ﾒｰﾙF]
				(
				 [ProgramID]
				,[ﾒｰﾙｱﾄﾞﾚｽ]
				,[ﾌｧｲﾙ名]
				,[行番号]
				,[企業名]
				,[営業所名]
				,[ﾒｯｾｰｼﾞ]
				,[送信者ﾌﾗｸﾞ]
				)
				VALUES
				(
				  @strProgramID
				 ,@strMailAddress
				 ,''
				 ,99999
				 ,''
				 ,''
				 ,'上記のエラーについて、再取込指示を行ってください'
				 ,0
				)

			--エラー判別処理
			SELECT @intError = @@error
			IF @intError <> 0 GOTO Error_Proc

		--コミット
		COMMIT TRANSACTION

	END

	/* カーソルを閉じる */
	CLOSE csrReImportPos

	/* カーソルを削除 */
	DEALLOCATE csrReImportPos

	/* ---------------------------*/
	/*   ⑥POS再取込指示F更新     */
	/* ---------------------------*/
	UPDATE [L_POS再取込指示F]
	   SET [ﾒｰﾙ送信ﾌﾗｸﾞ]  = 1
	 WHERE [ﾒｰﾙ送信ﾌﾗｸﾞ]  = 0
	   AND [取込処理日時] < @strNowDate

	--エラー判別処理
	SELECT @intError = @@error
	IF @intError <> 0 GOTO Error_Proc

END

RETURN 0


/* エラー時処理 */
Error_Proc:
	--ロールバック
	ROLLBACK TRANSACTION

	IF @intError = 0
		RETURN @@error
	ELSE
		RETURN @intError



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

