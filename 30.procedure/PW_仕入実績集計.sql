SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PW_仕入実績集計
GO

CREATE  PROCEDURE PW_仕入実績集計
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output
AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_仕入実績集計
■	版数			:	1.0.3
■	機能概要	:	仕入実績の集計処理
■	引数			:@varZenkaiTime(IN)	前回集計日時
■						:@varKonkaiTime(IN)	今回集計日時
■	戻り値		:@msg(OUT)					エラーメッセージ
■	備考			:
■	更新履歴	: Rev 1.0.0 2002/04/25 	新規作成 by 山口
■	更新履歴	: Rev 1.0.1 2002/05/07 	抽出条件変更 by 山口
■	更新履歴	: Rev 1.0.2 2002/05/23 	月次実績積上げバグ修正 by 山口
■	更新履歴	: Rev 1.0.3 2003/03/12 	返品データの数量の積み上げ修正(マイナスされていない) by 山村
■	更新履歴	: Rev 3.6.27 2003/06/27 同一日付で日次集計をまたいだ更新日付を持つ食材がうまく集計されない by 山村
■	更新履歴	: Rev 3.6.30 2003/06/30 同一日付ででの同一食材がうまく集計されない by 山村
■	更新履歴	: Rev 4.10.6 2004/10/06 精算仕入日変更に伴う再集計対応 by toho大森
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*	定	義	*/
/*------------------*/
DECLARE @agstrQuery		varchar(1000)			--SQL文字列

DECLARE @numKigyoCd			numeric(8,0)			--企業CD
DECLARE @numTenpoCd			numeric(4,0)			--店舗CD
DECLARE @numBumonCd			numeric(4,0)			--部門CD
DECLARE @varSiirebi			varchar(10)				--仕入日
DECLARE @numSiireCd			numeric(8,0)			--仕入先CD
DECLARE @varSyokuCd			varchar(13)				--企業食材CD
DECLARE @monSiireSu			money							--仕入数量
DECLARE @numSiireKin		numeric(11,0)			--仕入金額
DECLARE @numSiireKint		numeric(11,0)			--店舗仕入金額
DECLARE @monSaiteiTnk		money							--最低単価
DECLARE @monSaikoTnk		money							--最高単価

DECLARE @monCount				money							--レコード件数

DECLARE @monSaiteiTnk2	money							--レコード件数
DECLARE @monSaikoTnk2		money							--レコード件数

DECLARE @errcd					int								--エラーコード

--仕入日次実績用カーソル定義
DECLARE csrSireDay CURSOR  FOR
	SELECT
		日次.企業CD,
		日次.店舗CD,
		日次.部門CD,
		日次.精算仕入日,
		日次.仕入先CD,
		日次.企業食材CD,
		Sum(CASE WHEN 日次２.伝票区分 IS NULL THEN 0
				 WHEN 日次２.伝票区分 = 1 THEN -日次２.仕入数量 ELSE 日次２.仕入数量 END) AS 仕入数量,
		Sum(CASE WHEN 日次２.伝票区分 IS NULL THEN 0
				 WHEN 日次２.伝票区分 = 1 THEN -日次２.仕入金額 ELSE 日次２.仕入金額 END) AS 仕入金額,
		Sum(CASE WHEN 日次２.伝票区分 IS NULL THEN 0
				 WHEN 日次２.伝票区分 = 1 THEN -日次２.店舗仕入金額 ELSE 日次２.店舗仕入金額 END) AS 店舗仕入金額
	FROM
		(SELECT DISTINCT
			WS_仕入実績集計F.企業CD,
			WS_仕入実績集計F.店舗CD,
			WS_仕入実績集計F.部門CD,
			WS_仕入実績集計F.精算仕入日,
			WS_仕入実績集計F.仕入先CD,
			S_仕入伝票MF.企業食材CD
		FROM WS_仕入実績集計F 
			INNER JOIN S_仕入伝票MF ON 
				WS_仕入実績集計F.企業CD = S_仕入伝票MF.企業CD
				AND WS_仕入実績集計F.企業伝票番号 = S_仕入伝票MF.企業伝票番号
		WHERE WS_仕入実績集計F.更新日付 <	@varKonkaiTime
		GROUP BY 
		WS_仕入実績集計F.企業CD,
		WS_仕入実績集計F.店舗CD,
		WS_仕入実績集計F.部門CD,
		WS_仕入実績集計F.精算仕入日,
		WS_仕入実績集計F.仕入先CD,
		S_仕入伝票MF.企業食材CD) 日次
	INNER JOIN 
		(SELECT 
			S_仕入伝票HF.企業CD,
			S_仕入伝票HF.企業伝票番号,
			S_仕入伝票HF.店舗CD,
			S_仕入伝票HF.部門CD,
			S_仕入伝票HF.精算仕入日,
			S_仕入伝票HF.仕入先CD,
			S_仕入伝票HF.伝票区分,
			S_仕入伝票MF.仕入数量,
			S_仕入伝票MF.仕入金額,
			S_仕入伝票MF.店舗仕入金額,
			S_仕入伝票MF.企業食材CD
		FROM S_仕入伝票HF 
			INNER JOIN S_仕入伝票MF ON
				S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD
				AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号) 日次２ ON 
	日次.企業CD = 日次２.企業CD
	AND 日次.店舗CD = 日次２.店舗CD 
	AND 日次.部門CD = 日次２.部門CD 
	AND 日次.精算仕入日 = 日次２.精算仕入日
	AND 日次.仕入先CD = 日次２.仕入先CD 
	AND 日次.企業食材CD = 日次２.企業食材CD
	GROUP BY 
	日次.企業CD,
	日次.店舗CD,
	日次.部門CD,
	日次.精算仕入日,
	日次.仕入先CD,
	日次.企業食材CD;

/*------------------*/
/*    日次集計処理     */
/*------------------*/

--BEGIN TRANSACTION	/* トランザクション */

	--カーソルのオープン
	OPEN csrSireDay
	
	--レコードデータの読み込み
	FETCH NEXT FROM csrSireDay
	INTO @numKigyoCd,@numTenpoCd,@numBumonCd,@varSiirebi,@numSiireCd,
		@varSyokuCd,@monSiireSu,@numSiireKin,@numSiireKint
	
	--取得レコード数分繰り返す
	WHILE @@FETCH_STATUS <> -1
		BEGIN
			--S_仕入日次実績Fの前回集計したデータを抽出
			SELECT @monCount = COUNT(*)
			FROM S_仕入日次実績F
			WHERE 企業CD = @numKigyoCd
				AND 店舗CD = @numTenpoCd
				AND 部門CD = @numBumonCd
				AND 仕入日 = @varSiirebi
				AND 仕入先CD = @numSiireCd
				AND 企業食材CD = @varSyokuCd
				
			IF @monCount = 0 
				--前回集計したデータがない場合、S_仕入日次実績Fにデータを追加
				INSERT INTO S_仕入日次実績F
				VALUES (@numKigyoCd,@numTenpoCd,@numBumonCd,@varSiirebi,
						@numSiireCd,@varSyokuCd,@monSiireSu,@numSiireKin,@numSiireKint,
						REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'))
			ELSE
				--前回集計したデータがある場合、S_仕入日次実績Fのデータを更新
				UPDATE S_仕入日次実績F SET
					仕入実績数量 = @monSiireSu,
					仕入実績金額 = @numSiireKin,
					店舗仕入実績金額 =  @numSiireKint,
					更新日付 = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
				WHERE 企業CD = @numKigyoCd
					AND 店舗CD = @numTenpoCd
					AND 部門CD = @numBumonCd
					AND 仕入日 = @varSiirebi
					AND 仕入先CD = @numSiireCd
					AND 企業食材CD = @varSyokuCd

			--エラー判別処理
			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Daily

			--次レコードの読み込み
			FETCH NEXT FROM csrSireDay 
			INTO @numKigyoCd,@numTenpoCd,@numBumonCd,@varSiirebi,@numSiireCd,
				@varSyokuCd,@monSiireSu,@numSiireKin,@numSiireKint
			
		END

	/* カーソルを閉じる */
	CLOSE csrSireDay
		
	/* カーソルを削除 */
	DEALLOCATE csrSireDay


-- 月次集計処理 

--仕入月次実績用カーソル定義
DECLARE csrSireMonth CURSOR  FOR
	SELECT 
		日次.企業CD,
		日次.店舗CD,
		日次.部門CD,
		(CASE WHEN 日次.精算仕入日<=日次.終了日 
		          THEN LEFT(日次.精算仕入日,7)
		          ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(m,1,日次.精算仕入日))) + '/' +
			       RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,1,日次.精算仕入日))),2) 
		END) AS 仕入年月,
		日次.仕入先CD,
		日次.企業食材CD,
		Sum(CASE WHEN 日次２.伝票区分 IS NULL THEN 0
				 WHEN 日次２.伝票区分 = 1 THEN -日次２.仕入数量 ELSE 日次２.仕入数量 END) AS 仕入数量,
		Sum(CASE WHEN 日次２.伝票区分 IS NULL THEN 0
				 WHEN 日次２.伝票区分 = 1 THEN -日次２.仕入金額 ELSE 日次２.仕入金額 END) AS 仕入金額,
		Sum(CASE WHEN 日次２.伝票区分 IS NULL THEN 0
				 WHEN 日次２.伝票区分 = 1 THEN -日次２.店舗仕入金額 ELSE 日次２.店舗仕入金額 END) AS 店舗仕入金額,
		min(CASE WHEN 日次２.仕入単価 IS NULL THEN 0
				 ELSE 日次２.仕入単価 END) AS 最低単価,
		max(CASE WHEN 日次２.仕入単価 IS NULL THEN 0
				 ELSE 日次２.仕入単価 END) AS 最高単価
	FROM (
		SELECT 
			WS_仕入実績集計F.企業CD,
			WS_仕入実績集計F.店舗CD,
			WS_仕入実績集計F.部門CD,
			WS_仕入実績集計F.仕入先CD,
			WS_仕入実績集計F.精算仕入日,
			min((CASE M_企業.決算日 
				WHEN 99 THEN
				 LEFT(CONVERT(VARCHAR,WS_仕入実績集計F.精算仕入日),8) + '01'
				ELSE 
				CONVERT(VARCHAR,DATEPART(YYYY,DATEADD(M,-1,WS_仕入実績集計F.精算仕入日)))
						+ '/'
					+ RIGHT('00' + CONVERT(VARCHAR,DATEPART(MM,DATEADD(M,-1,WS_仕入実績集計F.精算仕入日))),2)
					+ '/'
					+ RIGHT('00' + CONVERT(VARCHAR,M_企業.決算日 + 1),2) 
			END)) AS 開始日,
			max((CASE M_企業.決算日 
				WHEN 99 THEN CONVERT(VARCHAR,DATEPART(YYYY,DATEADD(D,-1,DATEADD(M,1,CONVERT(VARCHAR,LEFT(WS_仕入実績集計F.精算仕入日,8)) + '01')))) + '/' +
						  RIGHT('00' + CONVERT(VARCHAR,DATEPART(MM,DATEADD(D,-1,DATEADD(M,1,CONVERT(VARCHAR,LEFT(WS_仕入実績集計F.精算仕入日,8)) + '01')))),2) + '/' +
						  RIGHT('00' + CONVERT(VARCHAR,DATEPART(DD,DATEADD(D,-1,DATEADD(M,1,CONVERT(VARCHAR,LEFT(WS_仕入実績集計F.精算仕入日,8)) + '01')))),2) 
				ELSE LEFT(CONVERT(VARCHAR,WS_仕入実績集計F.精算仕入日),8) + RIGHT('00' + CONVERT(VARCHAR,M_企業.決算日),2) 
			END)) AS 終了日,
			S_仕入伝票MF.企業食材CD
		FROM WS_仕入実績集計F 
			INNER JOIN S_仕入伝票MF ON 
				WS_仕入実績集計F.企業CD = S_仕入伝票MF.企業CD
				AND WS_仕入実績集計F.企業伝票番号 = S_仕入伝票MF.企業伝票番号
			INNER JOIN M_企業 ON
				WS_仕入実績集計F.企業CD = M_企業.企業CD
				AND WS_仕入実績集計F.伝票区分 <> 2
		WHERE WS_仕入実績集計F.更新日付 <	@varKonkaiTime
		GROUP BY 
			WS_仕入実績集計F.企業CD,
			WS_仕入実績集計F.店舗CD,
			WS_仕入実績集計F.部門CD,
			WS_仕入実績集計F.仕入先CD,
			WS_仕入実績集計F.精算仕入日,
			S_仕入伝票MF.企業食材CD) 日次
	INNER JOIN 
		(SELECT 
			S_仕入伝票HF.企業CD,
			S_仕入伝票HF.企業伝票番号,
			S_仕入伝票HF.店舗CD,
			S_仕入伝票HF.部門CD,
			S_仕入伝票HF.精算仕入日,
			S_仕入伝票HF.仕入先CD,
			S_仕入伝票HF.伝票区分,
			S_仕入伝票MF.仕入数量,
			S_仕入伝票MF.仕入金額,
			S_仕入伝票MF.店舗仕入金額,
			S_仕入伝票MF.仕入単価,
			S_仕入伝票MF.企業食材CD
		FROM S_仕入伝票HF 
			INNER JOIN S_仕入伝票MF ON
				S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD
				AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号
				AND S_仕入伝票HF.伝票区分 <> 2) 日次２ ON 
	日次.企業CD = 日次２.企業CD
	AND 日次.店舗CD = 日次２.店舗CD 
	AND 日次.部門CD = 日次２.部門CD 
	AND 日次.仕入先CD = 日次２.仕入先CD 
	AND 日次.企業食材CD = 日次２.企業食材CD 
	AND 日次２.精算仕入日 BETWEEN 日次.開始日 AND 日次.終了日
	GROUP BY 
		日次.企業CD,
		日次.店舗CD,
		日次.部門CD,
		日次.仕入先CD,
		日次.企業食材CD,
		(CASE WHEN 日次.精算仕入日<=日次.終了日 
		          THEN LEFT(日次.精算仕入日,7)
		          ELSE CONVERT(VARCHAR,DATEPART(YYYY,DATEADD(M,1,日次.精算仕入日))) + '/' +
			       RIGHT('00' + CONVERT(VARCHAR,DATEPART(MM,DATEADD(M,1,日次.精算仕入日))),2) 
		END);


/*------------------*/
/*    月次集計処理     */
/*------------------*/

	--カーソルのオープン
	OPEN csrSireMonth
	
	--レコードデータの読み込み
	FETCH NEXT FROM csrSireMonth
	INTO @numKigyoCd,@numTenpoCd,@numBumonCd,@varSiirebi,@numSiireCd,
		@varSyokuCd,@monSiireSu,@numSiireKin,@numSiireKint,@monSaiteiTnk,@monSaikoTnk
	
	--取得レコード数分繰り返す
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		--S_仕入月次実績Fの前回集計したデータを抽出
		SELECT @monCount = COUNT(*),
				@monSaiteiTnk2 = min(最低単価),
				@monSaikoTnk2 = max(最高単価)
		FROM S_仕入月次実績F
		WHERE 企業CD = @numKigyoCd
			AND 店舗CD = @numTenpoCd
			AND 部門CD = @numBumonCd
			AND 仕入年月 = @varSiirebi
			AND 仕入先CD = @numSiireCd
			AND 企業食材CD = @varSyokuCd

		IF @monCount <> 0 
			DELETE S_仕入月次実績F
			WHERE 企業CD = @numKigyoCd
				AND 店舗CD = @numTenpoCd
				AND 部門CD = @numBumonCd
				AND 仕入年月 = @varSiirebi
				AND 仕入先CD = @numSiireCd
				AND 企業食材CD = @varSyokuCd
		
		--前回集計したデータがない場合、S_仕入月次実績Fにデータを追加
		INSERT INTO S_仕入月次実績F
		VALUES (@numKigyoCd,@numTenpoCd,@numBumonCd,@varSiirebi,@numSiireCd,
				@varSyokuCd,@monSiireSu,@numSiireKin,@numSiireKint,@monSaiteiTnk,@monSaikoTnk,
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'))

		select @errcd = @@error				
		IF @errcd <> 0 GOTO Error_Monthly

		--次レコードの読み込み
		FETCH NEXT FROM csrSireMonth 
		INTO @numKigyoCd,@numTenpoCd,@numBumonCd,@varSiirebi,@numSiireCd,
			@varSyokuCd,@monSiireSu,@numSiireKin,@numSiireKint,@monSaiteiTnk,@monSaikoTnk
	END

	/* カーソルを閉じる */
	CLOSE csrSireMonth
	
	/* カーソルを削除 */
	DEALLOCATE csrSireMonth

	--今回集計したデータを削除
	DELETE FROM WS_仕入実績集計F
	WHERE WS_仕入実績集計F.更新日付 <	@varKonkaiTime

	set @msg = '正常終了'

--COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_Daily:

	set @msg = '「PW_仕入実績集計(日次)」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '部門CD=[' + cast(@numBumonCd as varchar) + ']'
	set @msg = @msg + '仕入日=[' + cast(@varSiirebi as varchar) + ']'
	set @msg = @msg + '仕入先CD=[' + cast(@numSiireCd as varchar) + ']'
	set @msg = @msg + '企業食材CD=[' + cast(@varSyokuCd as varchar) + ']'
	set @msg = @msg + '数量=[' + cast(@monSiireSu as varchar) + ']'
	set @msg = @msg + '金額=[' + cast(@numSiireKin as varchar) + ']'
	set @msg = @msg + '単価=[' + cast(@numSiireKint as varchar) + ']'

	--ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1

Error_Monthly:

	set @msg = '「PW_仕入実績集計(月次)」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '部門CD=[' + cast(@numBumonCd as varchar) + ']'
	set @msg = @msg + '仕入日=[' + cast(@varSiirebi as varchar) + ']'
	set @msg = @msg + '仕入先CD=[' + cast(@numSiireCd as varchar) + ']'
	set @msg = @msg + '企業食材CD=[' + cast(@varSyokuCd as varchar) + ']'
	set @msg = @msg + '数量=[' + cast(@monSiireSu as varchar) + ']'
	set @msg = @msg + '金額=[' + cast(@numSiireKin as varchar) + ']'
	set @msg = @msg + '単価=[' + cast(@numSiireKint as varchar) + ']'
	set @msg = @msg + '最低単価=[' + cast(@monSaiteiTnk as varchar) + ']'
	set @msg = @msg + '最高単価=[' + cast(@monSaikoTnk as varchar) + ']'

	--ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

