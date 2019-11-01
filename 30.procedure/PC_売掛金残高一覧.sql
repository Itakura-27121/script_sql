SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PC_売掛金残高一覧
//  版数	: 001
//  機能概要: WC_売掛金残高一覧作成
//  引数	: 
//  戻り値	:
//  備考	:
//  更新履歴	: 2001/11/02 Rev 1.0.0 新規作成 by 高松
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/


DROP PROCEDURE PC_売掛金残高一覧
GO


CREATE PROCEDURE PC_売掛金残高一覧
	@KigyoCd		numeric(8,0),		/* 企業CD */
	@SessionID		varchar(20),		/* SESSIONID */
	@SystemDate		varchar(19),		/* システム日付 */
	@Taisyo			varchar(10)			/* 対象日 */

AS


SET NoCount ON


/********************/
/*       定義       */
/********************/

/* データチェック用変数 */
DECLARE @numChkCd			numeric(8,0)		/* マスタ・ファイル存在チェック用CD */

/* 日付データチェック用変数 */
DECLARE @varZenShimebi		varchar(10)			/* 前回締日 */

/* M_得意先カーソル用変数 */
DECLARE @numTokuisakiCd		numeric(8,0)		/* 得意先CD */
DECLARE @varTokuisakiNm		varchar(50)			/* 得意先名称 */
DECLARE @varTantoNm			varchar(50)			/* 担当者名称 */
DECLARE @numShimeDD			numeric(2,0)		/* 締日 */

/* C_請求締Fデータ取得用変数 */
DECLARE @varUrikakeshime	varchar(10)			/* 売掛締年月日 */
DECLARE @varZenZandaka		numeric(12,0)		/* 前回残高 */
DECLARE @varZenUrikake		numeric(12,0)		/* 売掛金額 */
DECLARE @varZenNyukinGak	numeric(12,0)		/* 入金額 */

/* C_売掛Fデータ取得用変数 */
DECLARE @numUrikakeGak		numeric(12,0)		/* 売掛金額 */

/* C_入金Fデータ取得用変数 */
DECLARE @numNyukinGak		numeric(12,0)		/* 入金額 */
DECLARE @numNebikiGak		numeric(12,0)		/* 値引額 */
DECLARE @numFurikomiTesuryo	numeric(12,0)		/* 振込手数料 */

/* データ算出用変数 */
DECLARE @numZenzandaka		numeric(12,0)		/* 前回残高金額(C_請求締Fデータ取得＆算出用) */
DECLARE @numNyukinKingak	numeric(12,0)		/* 入金金額 */
DECLARE @numZandaka			numeric(12,0)		/* 残高金額 */


/* その他の変数 */
DECLARE @intError 			int					/* エラーコード */


/*******************************/
/*            処理             */
/*******************************/


/*----------------------*/
/* M_得意先存在チェック */
/*----------------------*/
SET @numChkCd=0

SELECT 
	@numChkCd=M_得意先.得意先CD 
FROM 
	M_得意先 
WHERE 
	M_得意先.企業CD=@KigyoCd

IF @numChkCd=0
	RETURN 100


/*------------------------*/
/* M_得意先のデータを取得 */
/*------------------------*/
DECLARE csrTokuisakiM CURSOR FOR
SELECT 
	M_得意先.得意先CD,
	M_得意先.得意先名称,
	M_得意先.氏名,
	M_得意先.締日
FROM 
	M_得意先
WHERE 
	M_得意先.企業CD=@KigyoCd
ORDER BY 
	M_得意先.得意先CD


/* カーソルのオープン */
OPEN csrTokuisakiM


/*------------------------*/
/* レコードデータの読込み */
/*------------------------*/
FETCH NEXT FROM csrTokuisakiM 
INTO		@numTokuisakiCd,
			@varTokuisakiNm,
			@varTantoNm,
			@numShimeDD

/* トランザクション */
BEGIN TRANSACTION


/* 取得レコード数分繰り返す */
WHILE @@FETCH_STATUS <> -1

BEGIN		--「WHILE @@FETCH_STATUS <> -1」のBEGIN
	
	/* 対象日のデータをセットする */
	SET @Taisyo=CONVERT(varchar,DATEPART(yyyy,@Taisyo))  + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/' + 
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@Taisyo)),2)

	IF @numShimeDD=0		/* 締日がZERO(随時)の場合 */
		BEGIN
		
		/*-------------------------*/
		/* C_請求締Fのデータを取得 */
		/*-------------------------*/
		SET @varZenShimebi=NULL
		SET @numZenzandaka=0
		SET @numUrikakeGak=0
		SET @numNyukinGak=0
		
		SELECT
			@varZenShimebi=C_請求締F.締日,
			@numZenzandaka=C_請求締F.前回残高,
			@numUrikakeGak=C_請求締F.売掛金額,
			@numNyukinGak=C_請求締F.入金額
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
					締日<@Taisyo
				) AS 売掛締
				) AS 売掛締F
		WHERE
			C_請求締F.企業CD=売掛締F.企業CD AND 
			C_請求締F.得意先CD=売掛締F.得意先CD AND 
			C_請求締F.締日=売掛締F.締日

		/* NULLチェック */
		IF @varZenShimebi IS NULL
			BEGIN
			SET @varZenShimebi = '0000/00/00'
			END
		IF @numZenzandaka IS NULL
			BEGIN
			SET @numZenzandaka=0
			END
		IF @numUrikakeGak IS NULL
			BEGIN
			SET @numUrikakeGak=0
			END
		IF @numNyukinGak IS NULL
			BEGIN
			SET @numNyukinGak=0
			END

		/* 前回残高金額を求める */
		SET @numZenzandaka=@numZenzandaka+@numUrikakeGak-@numNyukinGak

		END		-- 締日がZERO(随時)の場合のEND

	ELSE
		BEGIN		/* 締日がZERO(随時)の以外の場合 */

		/*------------------*/
		/* 前回締日を求める */
		/*------------------*/
		/* 対象日と同月の締日を求める */
		IF @numShimeDD=99		/* 月末の場合 */
			BEGIN
			SET @varZenShimebi=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
							CONVERT(varchar,DATEPART(mm,@Taisyo)) + '/01'))
			SET @varZenShimebi=CONVERT(varchar,DATEPART(yyyy,@varZenShimebi))  + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varZenShimebi)),2) + '/' + 
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varZenShimebi)),2)
			END
		/* 月末以外の場合 */
		ELSE
			BEGIN
			SET @varZenShimebi=CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/' + 
							RIGHT('00' + CONVERT(varchar,@numShimeDD),2)
			END

		/* 対象日より過去で直近の締日を求める→前回締日を求める */
		IF @Taisyo>@varZenShimebi		/* 対象日より過去の場合 */
			BEGIN
			SET @varZenShimebi=CONVERT(varchar,DATEPART(yyyy,@varZenShimebi)) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varZenShimebi)),2) + '/' + 
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varZenShimebi)),2)
			END
		ELSE	/* 対象日より後日の場合、前月の締日を求める */
			BEGIN
			IF @numShimeDD=99		/* 月末の場合 */
				BEGIN
				SET @varZenShimebi=DATEADD(d,-1,CONVERT(varchar,DATEPART(yyyy,@varZenShimebi)) + '/' +
						CONVERT(varchar,DATEPART(mm,@varZenShimebi)) + '/01')
				END
			ELSE	/* 月末以外の場合 */
				BEGIN
					SET @varZenShimebi=DATEADD(m,-1,@varZenShimebi)
				END
			SET @varZenShimebi=CONVERT(varchar,DATEPART(yyyy,@varZenShimebi)) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varZenShimebi)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varZenShimebi)),2)
			END

		/*-------------------------*/
		/* C_請求締Fのデータを取得 */
		/*-------------------------*/
		SET @varUrikakeshime=NULL
		SET @numZenzandaka=0
		SET @numUrikakeGak=0
		SET @numNyukinGak=0
		
		SELECT
			@varUrikakeshime=C_請求締F.締日,
			@numZenzandaka=C_請求締F.前回残高,
			@numUrikakeGak=C_請求締F.売掛金額,
			@numNyukinGak=C_請求締F.入金額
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
					締日<@Taisyo
				) AS 売掛締
				) AS 売掛締F
		WHERE
			C_請求締F.企業CD=売掛締F.企業CD AND 
			C_請求締F.得意先CD=売掛締F.得意先CD AND 
			C_請求締F.締日=売掛締F.締日

		/* NULLチェック */
		IF @numZenzandaka IS NULL
			BEGIN
			SET @numZenzandaka=0
			END
		IF @numUrikakeGak IS NULL
			BEGIN
			SET @numUrikakeGak=0
			END
		IF @numNyukinGak IS NULL
			BEGIN
			SET @numNyukinGak=0
			END

		/* 前回残高金額を算出する */
		SET @numZenzandaka=@numZenzandaka+@numUrikakeGak-@numNyukinGak

		/*----------------------------*/
		/* 締日のデータを日付になおす */
		/*----------------------------*/
		/* 締日がNULLの場合 */
		IF @varUrikakeshime IS NULL
			BEGIN
			SET @varUrikakeshime='0000/00/00'
			END
		ELSE
			BEGIN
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
			/* それ以外の場合 */
			ELSE
				BEGIN
				SET @varUrikakeshime=CONVERT(varchar,DATEPART(yyyy,@varUrikakeshime)) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varUrikakeshime)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varUrikakeshime)),2)
				END
			END

		/*-------------------------------------------------------------------------------*/
		/* ★★前回の締情報が存在しない場合(締日が算出した前回締日より前の日付)★★      */
		/* 締日～前回締日までの金額を集計、前回残高金額を算出する                      */
		/* [前回の締情報が存在する場合(締日=算出した前回締日の場合)は次のIF文を通らない] */
		/*-------------------------------------------------------------------------------*/
		IF @varZenShimebi>@varUrikakeshime
			BEGIN		--「前回の締情報が存在しない場合」のBEGIN	

			/* C_売掛Fのデータを集計 */
			SET @numUrikakeGak=0

			SELECT 
				@numUrikakeGak=SUM(売掛金額)
			FROM 
				C_売掛F 
			WHERE 
				企業CD=@KigyoCd AND 
				得意先CD=@numTokuisakiCd AND
				売上日>@varUrikakeshime AND 
				売上日<=@varZenShimebi 
			GROUP BY 
				企業CD, 得意先CD

			/* C_入金Fのデータを集計 */
			SET @numNyukinGak=0
			SET @numNebikiGak=0
			SET @numFurikomiTesuryo=0	
			
			SELECT 
				@numNyukinGak=SUM(入金額),
				@numNebikiGak=0,
				@numFurikomiTesuryo=0
			FROM C_入金F 
			WHERE 
				企業CD=@KigyoCd AND 
				得意先CD=@numTokuisakiCd AND 
				入金日>@varUrikakeshime AND
				入金日<=@varZenShimebi 
			GROUP BY 
				企業CD, 得意先CD

			/* NULLチェック */
			IF @numUrikakeGak=NULL
				BEGIN
				SET @numUrikakeGak=0
				END
			IF @numNyukinGak=NULL
				BEGIN
				SET @numNyukinGak=0
				END
			IF @numNebikiGak=NULL
				BEGIN
				SET @numNebikiGak=0
				END
			IF @numFurikomiTesuryo=NULL
				BEGIN
				SET @numFurikomiTesuryo=0
				END

			/* 前回残高金額を算出する */
			SET @numZenzandaka=@numZenzandaka+@numUrikakeGak-(@numNyukinGak+@numNebikiGak+@numFurikomiTesuryo)

			END	--「前回の締情報が存在しない場合」のEND

		END		--締日がZERO(随時)の場合のEND

	/*----------------------------------------------------------*/
	/* ◆◆前回締日～対象日までを集計し、残高金額を算出する◆◆ */
	/*----------------------------------------------------------*/
	/* C_売掛Fのデータを集計  */
	SET @numUrikakeGak=0

	SELECT 
		@numUrikakeGak=SUM(売掛金額)
	FROM 
		C_売掛F 
	WHERE 
		企業CD=@KigyoCd AND 
		得意先CD=@numTokuisakiCd AND 
		売上日>@varZenShimebi AND 
		売上日<=@Taisyo 
	GROUP BY 
		企業CD, 得意先CD


	/* C_入金Fのデータを集計  */
	SET @numNyukinGak=0
	SET @numNebikiGak=0
	SET @numFurikomiTesuryo=0	
	
	SELECT 
		@numNyukinGak=SUM(入金額),
		@numNebikiGak=0,
		@numFurikomiTesuryo=0 
	FROM 
		C_入金F 
	WHERE 
		企業CD=@KigyoCd AND 
		得意先CD=@numTokuisakiCd AND 
		入金日>@varZenShimebi AND 
		入金日<=@Taisyo 
	GROUP BY 
		企業CD, 得意先CD

	/* NULLチェック */
	IF @numUrikakeGak=NULL
		BEGIN
		SET @numUrikakeGak=0
		END
	IF @numNyukinGak=NULL
		BEGIN
		SET @numNyukinGak=0
		END
	IF @numNebikiGak=NULL
		BEGIN
		SET @numNebikiGak=0
		END
	IF @numFurikomiTesuryo=NULL
		BEGIN
		SET @numFurikomiTesuryo=0
		END

	/* 入金金額を求める */
	SET @numNyukinKingak=0
	SET @numNyukinKingak=@numNyukinGak+@numNebikiGak+@numFurikomiTesuryo

	/* 残高金額を求める */
	SET @numZandaka=0
	SET @numZandaka=@numZenzandaka+@numUrikakeGak-@numNyukinKingak

	/*-------------------------------*/
	/* WC_売掛金残高一覧にデータ追加 */
	/*-------------------------------*/
	/* エラーコードをセット */
	SET @intError=99

	INSERT INTO 
		WC_売掛金残高一覧 ( 
		企業CD,
		SESSIONID,
		作成日時,
		得意先CD,
		得意先名称,
		担当者名称,
		前回残高金額,
		入金金額,
		売掛金額,
		残高金額 )
	VALUES (
		@KigyoCd,
		@SessionID,		
		@SystemDate,		
		@numTokuisakiCd,
		left(@varTokuisakiNm,14),
		left(@varTantoNm,9),
		@numZenzandaka,
		@numNyukinKingak,
		@numUrikakeGak,
		@numZandaka )

	IF @@error <> 0 GOTO ERROR_ROLLBACK

	/*--------------------*/
	/* 次レコードの読込み */
	/*--------------------*/
	FETCH NEXT FROM csrTokuisakiM 
	INTO	@numTokuisakiCd,
			@varTokuisakiNm,
			@varTantoNm,
			@numShimeDD


END	--「WHILE @@FETCH_STATUS <> -1」のEND


/* カーソルを閉じる */
CLOSE csrTokuisakiM

/* カーソルを削除 */
DEALLOCATE csrTokuisakiM


/*-------------------------------*/
/* WC_売掛金残高一覧存在チェック */
/*-------------------------------*/
SET @numChkCd=0

SELECT
	@numChkCd=WC_売掛金残高一覧.企業CD
FROM 
	WC_売掛金残高一覧 
WHERE 
	WC_売掛金残高一覧.企業CD=@KigyoCd AND 
	WC_売掛金残高一覧.SESSIONID=@SessionID AND 
	WC_売掛金残高一覧.作成日時=@SystemDate

IF @numChkCd=0
	BEGIN
	SET @intError=200
	IF @intError <> 0 GOTO ERROR_ROLLBACK
	END


/*----------------*/
/* 正常終了時の処理  */
/*----------------*/
/* コミット */
COMMIT TRANSACTION		
RETURN 0 


/*--------------*/
/* エラー時の処理  */
/*-------------*/
ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION	
RETURN @intError


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

