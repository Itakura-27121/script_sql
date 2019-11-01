SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PC_売掛元帳
//  版数	: 001
//  機能概要: WC_売掛元帳作成
//  引数	: 
//  戻り値	:
//  備考	:
//  更新履歴: 2001/11/02 Rev 1.0.0 新規作成 by 高松
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/


DROP PROCEDURE PC_売掛元帳
GO


CREATE PROCEDURE PC_売掛元帳
	@KigyoCd		numeric(8,0),		/* 企業CD */
	@SessionID		varchar(20),		/* SESSIONID */
	@SystemDate		varchar(19),		/* システム日付 */
	@TokuiData		varchar(5000),		/* 得意先CD */
	@TaisyoF		varchar(10),		/* 対象日(From) */
	@TaisyoT		varchar(10)			/* 対象日(To) */

AS


SET NoCount ON


/********************/
/*       定義       */
/********************/

/* データチェック用変数 */
DECLARE @numChkCd1			numeric(8,0)		/* マスタ・ファイル存在チェック用CD */
DECLARE @numChkCd2			numeric(8,0)		/* マスタ・ファイル存在チェック用CD */

/* M_得意先カーソル用変数 */
DECLARE @numTokuisakiCd		numeric(8,0)		/* 得意先CD */
DECLARE @varTokuisakiNm		varchar(50)			/* 得意先名称 */
DECLARE @numShimeDD			numeric(2,0)		/* 締日 */

/* C_請求締Fデータ取得用変数 */
DECLARE @varUrikakeshime	varchar(10)			/* 売掛締年月日 */
DECLARE @varZenZandaka		numeric(12,0)		/* 前回残高 */
DECLARE @varZenUrikake		numeric(12,0)		/* 売掛金額 */
DECLARE @varZenNyukinGak	numeric(12,0)		/* 入金額 */

/* C_売掛Fデータ取得用変数 */
DECLARE @varUriYMD			varchar(10)			/* 年月日 */
DECLARE @numUriDenpyo		numeric(8,0)		/* 伝票番号 */
DECLARE @numUriTenpoCd		numeric(4,0)		/* 店舗CD */
DECLARE @varUriTenpoNm		varchar(50)			/* 店舗名称 */
DECLARE @varUriTime			varchar(5)			/* 時間 */
DECLARE @numUriKyakusu		numeric(3,0)		/* 客数 */
DECLARE @numUriGak			numeric(12,0)		/* 売掛金額 */

/* C_入金Fデータ取得用変数 */
DECLARE @varNyuYMD			varchar(10)			/* 年月日 */
DECLARE @numNyuDenpyo		numeric(8,0)		/* 伝票番号 */
DECLARE @numNyuHoho			numeric(1,0)		/* 入金方法 */
DECLARE @varNyuHohoNm		varchar(6)			/* 入金方法名称 */
DECLARE @numNyuGak			numeric(12,0)		/* 入金額 */
DECLARE @numNyuNebiki		numeric(12,0)		/* 値引額 */
DECLARE @numNyuTesuryo		numeric(12,0)		/* 振込手数料 */

/* データ算出用変数 */
DECLARE @numZandaka			numeric(12,0)		/* 前回残高金額(C_請求締Fデータ取得＆算出用) */
DECLARE @intLength			int					/* LENGTH */

/* その他の変数 */
DECLARE @intError 			int					/* エラーコード */


/*******************************/
/*            処理             */
/*******************************/


/*----------------------*/
/* M_得意先存在チェック */
/*----------------------*/
SET @numChkCd1=0

SELECT 
	@numChkCd1=M_得意先.得意先CD 
FROM 
	M_得意先 
WHERE 
	M_得意先.企業CD=@KigyoCd

IF @numChkCd1=0
	RETURN 100


/*------------------------*/
/* M_得意先のデータを取得 */
/*------------------------*/
DECLARE csrTokuisakiM CURSOR FOR
SELECT 
	M_得意先.得意先CD,
	M_得意先.得意先名称,
	M_得意先.締日
FROM 
	M_得意先
WHERE 
	M_得意先.企業CD=@KigyoCd
ORDER BY 
	M_得意先.得意先CD


/* カーソルのオープン */
OPEN csrTokuisakiM

/* レコードデータの読込み */
FETCH NEXT FROM csrTokuisakiM 
INTO		@numTokuisakiCd,
			@varTokuisakiNm,
			@numShimeDD

/* トランザクション */
BEGIN TRANSACTION


/* 取得レコード数分繰り返す */
WHILE @@FETCH_STATUS <> -1

BEGIN		--「WHILE @@FETCH_STATUS <> -1」のBEGIN

	/* 得意先CDチェック */
	SET @intLength=1
	WHILE @intLength<=LEN(@TokuiData)
		BEGIN
		IF @numTokuisakiCd=CONVERT(int,SUBSTRING(@TokuiData,@intLength,8))
			BEGIN
				BREAK
			END
		SET @intLength=@intLength + 8
		END

	/* C_入金Fチェック */
	SET @numChkCd1=NULL
	SELECT 
		@numChkCd1=C_入金F.企業CD 
	FROM 
		C_入金F 
	WHERE 
		C_入金F.企業CD=@KigyoCd AND 
		C_入金F.得意先CD=@numTokuisakiCd AND 
		C_入金F.入金日>=@TaisyoF AND 
		C_入金F.入金日<=@TaisyoT 

	/* C_売掛Fチェック */
	SET @numChkCd2=NULL
	SELECT 
		@numChkCd2=C_売掛F.企業CD 
	FROM 
		C_売掛F,M_店舗 
	WHERE 
		C_売掛F.企業CD=@KigyoCd AND 
		C_売掛F.得意先CD=@numTokuisakiCd AND 
		C_売掛F.売上日>=@TaisyoF AND 
		C_売掛F.売上日<=@TaisyoT AND
		C_売掛F.企業CD=M_店舗.企業CD AND 
		C_売掛F.店舗CD=M_店舗.店舗CD 

	/*----------------------------------------------------------------*/
	/* 得意先CDが一致してC_入金F、又は、C_売掛Fにデータが存在する場合 */
	/* C_請求締Fのデータを取得                                        */
	/*----------------------------------------------------------------*/
	IF @intLength<=LEN(@TokuiData) AND (@numChkCd1 IS NOT NULL OR @numChkCd2 IS NOT NULL)

		BEGIN
		/* 対象日のデータをセットする */
		SET @TaisyoF=CONVERT(varchar,DATEPART(yyyy,@TaisyoF))  + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@TaisyoF)),2) + '/' + 
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@TaisyoF)),2)
		SET @TaisyoT=CONVERT(varchar,DATEPART(yyyy,@TaisyoT))  + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@TaisyoT)),2) + '/' + 
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@TaisyoT)),2)


		/*-------------------------*/
		/* C_請求締Fのデータを取得 */
		/*-------------------------*/
		SET @varUrikakeshime=NULL
		SET @numZandaka=0
		SET @numUriGak=0
		SET @numNyuGak=0
		
		SELECT
			@varUrikakeshime=C_請求締F.締日,
			@numZandaka=C_請求締F.前回残高,
			@numUriGak=C_請求締F.売掛金額,
			@numNyuGak=C_請求締F.入金額
		FROM	
			C_請求締F,
			(SELECT
				MAX(企業CD) AS 企業CD,
				MAX(得意先CD) AS 得意先CD,
				MAX(締日) AS 締日
			FROM
				(SELECT
					企業CD,
					得意先CD,
					締日
				FROM
					C_請求締F
				WHERE
					企業CD=@KigyoCd AND 
					得意先CD=@numTokuisakiCd AND 
					締日<@TaisyoF
				) AS 売掛締
				) AS 売掛締F
		WHERE
			C_請求締F.企業CD=売掛締F.企業CD AND 
			C_請求締F.得意先CD=売掛締F.得意先CD AND 
			C_請求締F.締日=売掛締F.締日

		/* NULLチェック */
		IF @numZandaka IS NULL
			BEGIN
			SET @numZandaka=0
			END
		IF @numUriGak IS NULL
			BEGIN
			SET @numUriGak=0
			END
		IF @numNyuGak IS NULL
			BEGIN
			SET @numNyuGak=0
			END

		/* 前回残高金額を算出する */
		SET @numZandaka=@numZandaka+@numUriGak-@numNyuGak

		/*--------------------------------------------------*/
		/* ★★C_請求締Fより必要なデータを取得した場合★★  */
		/*--------------------------------------------------*/
		IF @varUrikakeshime IS NOT NULL
			BEGIN		--C_請求締Fより必要なデータを取得した場合のBEGIN	

			/*----------------------------*/
			/* 締日のデータを日付になおす */
			/*----------------------------*/
			/* 締日が月末日の場合 */
			IF RIGHT(@varUrikakeshime,2)='99'
				BEGIN
				SET @varUrikakeshime=LEFT(CONVERT(varchar,@varUrikakeshime),8) + '01'
				SET @varUrikakeshime=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@varUrikakeshime)) + '/' +
								CONVERT(varchar,DATEPART(mm,@varUrikakeshime)) + '/01'))
				SET @varUrikakeshime=CONVERT(varchar,DATEPART(yyyy,@varUrikakeshime)) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varUrikakeshime)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varUrikakeshime)),2)
				END
			ELSE	/* それ以外の場合 */
				BEGIN
				SET @varUrikakeshime=CONVERT(varchar,DATEPART(yyyy,@varUrikakeshime)) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varUrikakeshime)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varUrikakeshime)),2)
				END
			END
		ELSE
			BEGIN
			SET @varUrikakeshime='0000/00/00'
			END

		/*--------------------------------------------------------*/
		/* 締日～対象日(From)までの金額を集計、繰越残高を算出する */
		/*--------------------------------------------------------*/
		/* C_売掛Fのデータを集計 */
		SET @numUriGak=0

		SELECT 
			@numUriGak=SUM(売掛金額)
		FROM 
			C_売掛F 
		WHERE 
			企業CD=@KigyoCd AND 
			得意先CD=@numTokuisakiCd AND
			売上日>@varUrikakeshime AND 
			売上日<@TaisyoF
		GROUP BY 
			企業CD, 得意先CD

		/* C_入金Fのデータを集計 */
		SET @numNyuGak=0
		SET @numNyuNebiki=0
		SET @numNyuTesuryo=0	
		
		SELECT 
			@numNyuGak=SUM(入金額)
		FROM 
			C_入金F 
		WHERE 
			企業CD=@KigyoCd AND 
			得意先CD=@numTokuisakiCd AND 
			入金日>@varUrikakeshime AND
			入金日<@TaisyoF
		GROUP BY 
			企業CD, 得意先CD

		/* NULLチェック */
		IF @numUriGak=NULL
			BEGIN
			SET @numUriGak=0
			END
		IF @numNyuGak=NULL
			BEGIN
			SET @numNyuGak=0
			END

		/* 前回残高金額を算出する */
		SET @numZandaka=@numZandaka+@numUriGak-@numNyuGak

		/*-------------------------*/
		/* WC_売掛元帳にデータ追加 */
		/*-------------------------*/
		/* エラーコードをセット */
		SET @intError=99

		/*----------*/
		/* 繰越残高 */
		/*----------*/
		INSERT INTO 
			WC_売掛元帳 
		VALUES (
			@KigyoCd,			--企業CD
			@SessionID,			--セッションID
			@SystemDate,		--システム日付
			@numTokuisakiCd,	--得意先CD
			@varTokuisakiNm,	--得意先名称
			1,					--表示ﾌﾗｸﾞ(繰越残高)
			'',					--年月日
			0,					--伝票番号
			'',					--入金方法
			0,					--入金金額
			0,					--値引
			0,					--振込手数料
			0,					--店舗CD
			'',					--店舗名称
			'',					--時間
			0,					--客数
			0,					--売掛金額
			@numZandaka )		--残高金額

		IF @@error <> 0 GOTO ERROR_ROLLBACK

		/*-----------------*/
		/* C_売掛Fのデータ */
		/*-----------------*/
		DECLARE csrUrikakeF CURSOR FOR
		SELECT 
			C_売掛F.売上日,
			C_売掛F.伝票番号,
			C_売掛F.店舗CD,
			M_店舗.店舗名称,
			C_売掛F.売上時間,
			SUM(C_売掛F.客数),
			SUM(C_売掛F.売掛金額)
		FROM 
			C_売掛F,M_店舗 
		WHERE 
			C_売掛F.企業CD=@KigyoCd AND 
			C_売掛F.得意先CD=@numTokuisakiCd AND 
			C_売掛F.売上日>=@TaisyoF AND 
			C_売掛F.売上日<=@TaisyoT AND
			C_売掛F.企業CD=M_店舗.企業CD AND 
			C_売掛F.店舗CD=M_店舗.店舗CD 
		GROUP BY 
			C_売掛F.企業CD, C_売掛F.得意先CD,C_売掛F.店舗CD, M_店舗.店舗名称, C_売掛F.売上日, C_売掛F.伝票番号, C_売掛F.売上時間
		ORDER BY 
			C_売掛F.得意先CD,C_売掛F.店舗CD,C_売掛F.売上日,C_売掛F.伝票番号

		/* カーソルのオープン */
		OPEN csrUrikakeF

		/* レコードデータの読込み */
		FETCH NEXT FROM csrUrikakeF 
		INTO		@varUriYMD,
					@numUriDenpyo,
					@numUriTenpoCd,
					@varUriTenpoNm,
					@varUriTime,
					@numUriKyakusu,
					@numUriGak

		/* 取得レコード数分繰り返す */
		WHILE @@FETCH_STATUS <> -1
			BEGIN		--「WHILE @@FETCH_STATUS <> -1」のBEGIN

			/* NULLチェック */
			IF @numUriKyakusu=NULL
				BEGIN
				SET @numUriKyakusu=0
				END
			IF @numUriGak=NULL
				BEGIN
				SET @numUriGak=0
				END
			IF @varUriTime=NULL
				BEGIN
				SET @varUriTime=' '
				END

			/* 残高金額を求める */
			SET @numZandaka=@numZandaka+@numUriGak

			/* WC_売掛元帳登録 */
			INSERT INTO 
				WC_売掛元帳 
			VALUES (
				@KigyoCd,			--企業CD
				@SessionID,			--セッションID
				@SystemDate,		--システム日付
				@numTokuisakiCd,	--得意先CD
				@varTokuisakiNm,	--得意先名称
				2,					--表示ﾌﾗｸﾞ
				@varUriYMD,			--年月日ﾞ
				@numUriDenpyo,		--伝票番号
				'　',				--入金方法
				0,					--入金金額
				0,					--値引
				0,					--振込手数料
				@numUriTenpoCd,		--店舗CD
				@varUriTenpoNm,		--店舗名称
				@varUriTime,		--時間
				@numUriKyakusu,		--客数
				@numUriGak,			--売掛金額
				@numZandaka )		--残高金額

			IF @@error <> 0 GOTO ERROR_ROLLBACK

			/* 次レコードの読込み */
			FETCH NEXT FROM csrUrikakeF 
			INTO		@varUriYMD,
						@numUriDenpyo,
						@numUriTenpoCd,
						@varUriTenpoNm,
						@varUriTime,
						@numUriKyakusu,
						@numUriGak

			END		-- csrUrikakeF「WHILE @@FETCH_STATUS <> -1」のEND

		/* カーソルを閉じる */
		CLOSE csrUrikakeF

		/* カーソルを削除 */
		DEALLOCATE csrUrikakeF

		IF @@error <> 0 GOTO ERROR_ROLLBACK

		/*-----------------*/
		/* C_入金Fのデータ */
		/*-----------------*/
		DECLARE csrNyukinF CURSOR FOR
		SELECT 
			入金日,
			入金伝票番号,
			入金方法,
			SUM(入金額),
			AVG(値引額),
			AVG(振込手数料) 
		FROM 
			C_入金F 
		WHERE 
			企業CD=@KigyoCd AND 
			得意先CD=@numTokuisakiCd AND 
			入金日>=@TaisyoF AND 
			入金日<=@TaisyoT 
		GROUP BY 
			企業CD, 得意先CD, 入金日, 入金伝票番号, 入金方法
		ORDER BY 
			得意先CD,入金日,入金伝票番号

		/* カーソルのオープン */
		OPEN csrNyukinF

		/* レコードデータの読込み */
		FETCH NEXT FROM csrNyukinF 
		INTO		@varNyuYMD,
					@numNyuDenpyo,
					@numNyuHoho,
					@numNyuGak,
					@numNyuNebiki,
					@numNyuTesuryo

		/* 取得レコード数分繰り返す */
		WHILE @@FETCH_STATUS <> -1

			BEGIN		--「WHILE @@FETCH_STATUS <> -1」のBEGIN

			/* NULLチェック */
			IF @numNyuDenpyo=NULL
				BEGIN
				SET @numNyuDenpyo=0
				END
			IF @numNyuGak=NULL
				BEGIN
				SET @numNyuGak=0
				END
			IF @numNyuNebiki=NULL
				BEGIN
				SET @numNyuNebiki=0
				END
			IF @numNyuTesuryo=NULL
				BEGIN
				SET @numNyuTesuryo=0
				END

			/* 残高金額を求める */
			SET @numZandaka=@numZandaka-@numNyuGak

			/* 入金方法を変換 */
			SET @varNyuHohoNm = CASE @numNyuHoho
				WHEN 0 THEN ('振込')
				WHEN 1 THEN ('現金')
				WHEN 2 THEN ('小切手')
				WHEN 3 THEN ('手形')
				WHEN 4 THEN ('相殺')
				ELSE ('　')
			END

			/* WC_売掛元帳登録 */
			INSERT INTO 
				WC_売掛元帳 
			VALUES (
				@KigyoCd,			--企業CD
				@SessionID,			--セッションID
				@SystemDate,		--システム日付
				@numTokuisakiCd,	--得意先CD
				@varTokuisakiNm,	--得意先名称
				3,					--表示ﾌﾗｸﾞ
				@varNyuYMD,			--年月日
				@numNyuDenpyo,		--伝票番号
				@varNyuHohoNm,		--入金方法
				@numNyuGak-@numNyuNebiki-@numNyuTesuryo,	--入金金額
				@numNyuNebiki,		--値引
				@numNyuTesuryo,		--振込手数料
				0,					--店舗CD
				'',					--店舗名称
				' ',				--時間
				0,					--客数
				0,					--売掛金額
				@numZandaka )		--残高金額

			IF @@error <> 0 GOTO ERROR_ROLLBACK

			/* 次レコードの読込み */
			FETCH NEXT FROM csrNyukinF 
			INTO		@varNyuYMD,
						@numNyuDenpyo,
						@numNyuHoho,
						@numNyuGak,
						@numNyuNebiki,
						@numNyuTesuryo

			END		-- csrNyukinF「WHILE @@FETCH_STATUS <> -1」のEND

		/* カーソルを閉じる */
		CLOSE csrNyukinF

		/* カーソルを削除 */
		DEALLOCATE csrNyukinF

		IF @@error <> 0 GOTO ERROR_ROLLBACK

		END		-- 得意先が一致した場合のEND

	/*--------------------*/
	/* 次レコードの読込み */
	/*--------------------*/
	FETCH NEXT FROM csrTokuisakiM 
	INTO	@numTokuisakiCd,
			@varTokuisakiNm,
			@numShimeDD


END	--csrTokuisakiM「WHILE @@FETCH_STATUS <> -1」のEND

/* カーソルを閉じる */
CLOSE csrTokuisakiM

/* カーソルを削除 */
DEALLOCATE csrTokuisakiM


/*-------------------------*/
/* WC_売掛元帳存在チェック */
/*-------------------------*/
SET @numChkCd1=0

SELECT
	@numChkCd1=WC_売掛元帳.企業CD
FROM 
	WC_売掛元帳 
WHERE 
	WC_売掛元帳.企業CD=@KigyoCd AND 
	WC_売掛元帳.SESSIONID=@SessionID AND 
	WC_売掛元帳.作成日時=@SystemDate

IF @numChkCd1=0
	BEGIN
	SET @intError=200
	IF @intError <> 0 GOTO ERROR_ROLLBACK
	END


/*------------------*/
/* 正常終了時の処理 */
/*------------------*/
/* コミット */
COMMIT TRANSACTION		
RETURN 0 


/*----------------*/
/* エラー時の処理 */
/*----------------*/
ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION	
RETURN @intError


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

