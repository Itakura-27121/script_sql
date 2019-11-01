SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PK_SVK_買掛金残高照会k
GO

CREATE  PROCEDURE PK_SVK_買掛金残高照会k
		@KigyoCd numeric(8,0),		/* 企業CD */
		@SessionID varchar(20),		/* SESSIONID */
		@SystemDate varchar(19),	/* システム日付 */
        @Taisyo varchar(10),		/* 対象日 */
        @YusenKbn numeric(1,0)		/* 仕入先CD表示優先順位 (0:仕入先CD,1:自社仕入先CD) */

AS


SET NoCount ON

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PK_SVK_買掛金残高照会k
 *	機能概要	: 買掛残高一覧プレビュー用の登録プロシージャ(軽減税率開始後)
 *	引数		: KigyoCd							: 企業CD
 *				: SessionID							: セッションID
 *				: SystemDate						: システム日付
 *				: Taisyo							: 対象日
 *				: YusenKbn							: 仕入先CD表示優先順位
 *	戻値		: 0(成功) or ｴﾗｰｺｰﾄﾞ
 *	備考		: 
 *	更新履歴	: Rev 19.6.28 No.18_015 軽減税率対応(s-57) by 白水
 ************************************************************************/

/********************/
/*       定義       */
/********************/

/* データチェック用変数 */
DECLARE @numChkCd numeric(8,0)		/* マスタ・ファイル存在チェック用CD */

/* 日付データチェック用変数 */
DECLARE @varDummyKaikake varchar(10)		/* ダミー買掛締年月日 */
DECLARE @varShimebi varchar(10)				/* 前回締日 */
DECLARE @varGetsumatsu varchar(10)			/* 月末日 */

/* M_企業仕入先カーソル用変数 */
DECLARE @numShiiresakiCd numeric(8,0)		/* 仕入先CD */
DECLARE @varShiiresakiNm varchar(30)		/* 仕入先略称 */
DECLARE @numShime_Day numeric(2,0)			/* 締日 */
DECLARE @numZandakaKanriKubun numeric(1,0)  /* 残高管理区分 */
DECLARE @varShiiresakiCd varchar(8)			/* 仕入先CD/自社仕入先CD */

/* S_買掛締Fデータ取得用変数 */
DECLARE @varKaikakeshime varchar(10)		/* 買掛締年月日 */

/* K_支払伝票HFデータ取得用変数 */
DECLARE @numShiharai numeric(12,0)			/* 支払金額 */

/* S_仕入伝票HFデータ取得用変数 */
DECLARE @numShiire numeric(12,0)			/* 仕入金額 */
DECLARE @numSyouhizei numeric(12,0)			/* 消費税金額 */

/* S_仕入伝票HFデータ取得用変数 */
DECLARE @numUtizeiSyouhizei numeric(10,0)		/* 内税対象金額 */

/* データ算出用変数 */
DECLARE @numZenzandaka numeric(12,0)		/* 前回残高金額(S_買掛締Fデータ取得＆算出用) */
DECLARE @numZeikomishiire numeric(12,0)		/* 税込仕入金額 */
DECLARE @numZandaka numeric(12,0)			/* 残高金額 */
DECLARE @numZeinukishiire numeric(10,0)		/* 税抜仕入金額 */


/* その他の変数 */
DECLARE @intError int				/* エラーコード */


/********************/
/*       処理       */
/********************/


/*----------------------------*/
/* M_企業仕入先存在チェック   */
/*----------------------------*/
SET @numChkCd=0

SELECT
	@numChkCd=M_企業仕入先.仕入先CD
FROM 
	M_企業仕入先 with(nolock)	
WHERE 
	M_企業仕入先.企業CD=@KigyoCd

IF @numChkCd=0
	RETURN 100


/*------------------------------*/
/* M_企業仕入先のデータを取得   */
/*------------------------------*/
DECLARE csrShiiresakiM CURSOR FOR
SELECT
	M_企業仕入先.仕入先CD,
	M_企業仕入先.仕入先略称,
	M_企業仕入先.締日,
	M_企業仕入先.残高管理区分,
	M_企業仕入先.自社仕入先CD
FROM 
	M_企業仕入先 with(nolock)	
WHERE 
	M_企業仕入先.企業CD=@KigyoCd
ORDER BY 
	M_企業仕入先.仕入先CD


/* カーソルのオープン */
OPEN csrShiiresakiM


/*------------------------------*/
/* レコードデータの読込み       */
/*------------------------------*/
FETCH NEXT FROM csrShiiresakiM 
INTO		@numShiiresakiCd,	
			@varShiiresakiNm,
			@numShime_Day,
			@numZandakaKanriKubun,
			@varShiiresakiCd


/* 取得レコード数分繰り返す */
WHILE @@FETCH_STATUS <> -1

BEGIN		--「WHILE @@FETCH_STATUS <> -1」のBEGIN
	
	/*支払先CDをセットする*/
	IF @varShiiresakiCd = '' OR  @varShiiresakiCd Is Null OR @YusenKbn=0
		SET @varShiiresakiCd = Right('        ' + CONVERT(varchar,@numShiiresakiCd),8)
	ELSE
		IF IsNumeric(@varShiiresakiCd)=1
			SET @varShiiresakiCd = Right('        ' + @varShiiresakiCd,8)
		
	/*------------------*/
	/* 前回締日を求める */
	/*------------------*/
	/* 対象日のデータをセットする */
	SET @Taisyo=CONVERT(varchar,DATEPART(yyyy,@Taisyo))  + '/' +
					  RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/' + 
					  RIGHT('00' + CONVERT(varchar,DATEPART(dd,@Taisyo)),2)	

	/* 対象日と同月の締日を求める */
	IF @numShime_Day=99		/* 月末の場合 */
		BEGIN
		SET @varShimebi=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,
					  DATEPART(yyyy,@Taisyo)) + '/' +
					  CONVERT(varchar,DATEPART(mm,@Taisyo)) + '/01'))
		SET @varShimebi=CONVERT(varchar,DATEPART(yyyy,@varShimebi))  + '/' +
					  RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' + 
					  RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)		
		END

	ELSE	/* 月末以外の場合 */
		BEGIN
		SET @varShimebi=CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
					  RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/' + 
					  RIGHT('00' + CONVERT(varchar,@numShime_Day),2) 
		END

	/* 対象日より過去で直近の締日を求める→前回締日を求める */
	IF @Taisyo>@varShimebi		/* 対象日より過去の場合 */
		BEGIN
		SET @varShimebi=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
					  RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' + 
					  RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
		END
	ELSE	/* 対象日より後日の場合、前月の締日を求める */
		BEGIN
		IF @numShime_Day=99		/* 月末の場合 */
			BEGIN
			SET @varShimebi=DATEADD(d,-1,CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
					CONVERT(varchar,DATEPART(mm,@varShimebi)) + '/01')
			END
		ELSE	/* 月末以外の場合 */
			BEGIN
				SET @varShimebi=DATEADD(m,-1,@varShimebi)
			END
		SET @varShimebi=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
		END

	/*------------------------------*/
	/* ダミーの買掛締年月日を求める */
	/*------------------------------*/
	/*月末日を算出 */
	SET @varGetsumatsu=NULL
	SET @varGetsumatsu=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
					CONVERT(varchar,DATEPART(mm,@Taisyo)) + '/01'))
	SET @varGetsumatsu=CONVERT(varchar,DATEPART(yyyy,@varGetsumatsu)) + '/' + 
			 		RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varGetsumatsu)),2) + '/' +
			 		RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varGetsumatsu)),2)

	/* 対象日が月末日の場合 */
	IF @Taisyo=@varGetsumatsu
		BEGIN
		/* ダミーのデータを「99」にセット */
		SET @varDummyKaikake=NULL
		SET @varDummyKaikake=CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/99' 
		END
	ELSE	/* それ以外の場合 */
		BEGIN
		SET @varDummyKaikake=NULL
		SET @varDummyKaikake=CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@Taisyo)),2)
		END


	/*-----------------------------------------------------*/
	/* S_買掛締Fのデータを取得					  	       */
	/*	(買掛締年月日が対象日と等しい場合、「前月買掛残高」を取得)  */
	/*-----------------------------------------------------*/
	SET @varKaikakeshime=NULL
	SET @numZenzandaka=0
	
	SELECT
		@varKaikakeshime=S_買掛締F.買掛締年月日,
		@numZenzandaka=S_買掛締F.前月買掛残高
	FROM	
		S_買掛締F with(nolock)	
	WHERE
		企業CD=@KigyoCd
	AND 	仕入先CD=@numShiiresakiCd
	AND	買掛締年月日=@varDummyKaikake

	
	/* NULLチェック */
	IF @numZenzandaka IS NULL
		BEGIN
		SET @numZenzandaka=0
		END 
		


	/*--------------------------------------*/
	/* 	★★締日に締情報が存在しない場合★★ 	*/
	/* →再度S_買掛締Fを読んで必要なデータを取得 	*/
	/* [締日に締情報がある場合は次のIF文を通らない]  */
	/*--------------------------------------*/
	IF @numZenzandaka=0	/* 「前期買掛残高」のデータが「0」の場合 */

		BEGIN		--締日に締情報が存在しない場合のBEGIN

		/*--------------------------------------------------------------------*/
		/* S_買掛締Fのデータを取得						    		             */
		/*	(買掛締年月日が対象日に直近のデータを取得,但し対象日が締日の場合を含まない)  */
		/*--------------------------------------------------------------------*/
		SET @varKaikakeshime=NULL
		SET @numZenzandaka=0
		
		SELECT
			@varKaikakeshime=S_買掛締F.買掛締年月日,
			@numZenzandaka=S_買掛締F.当月買掛残高
		FROM	
			S_買掛締F with(nolock),
			(SELECT
				MAX(企業CD) AS 企業CD,
				MAX(仕入先CD) AS 仕入先CD,
				MAX(買掛締年月日) AS 買掛締年月日
			FROM
				(SELECT
					企業CD,
					仕入先CD,
					買掛締年月日
				FROM
					S_買掛締F with(nolock)
				WHERE
					企業CD=@KigyoCd
				AND 	仕入先CD=@numShiiresakiCd
				AND	買掛締年月日<@varDummyKaikake
				) AS 買掛締
				) AS 買掛締F
		WHERE
			S_買掛締F.企業CD=買掛締F.企業CD
		AND	S_買掛締F.仕入先CD=買掛締F.仕入先CD
		AND	S_買掛締F.買掛締年月日=買掛締F.買掛締年月日
	
		
		/* NULLチェック */
		IF @numZenzandaka IS NULL
			BEGIN
			SET @numZenzandaka=0
			END 


		/*--------------------------------------------------*/
		/* 	★★S_買掛締Fより必要なデータを取得した場合★★		 */
		/*--------------------------------------------------*/
		IF @varKaikakeshime IS NOT NULL

			BEGIN		--S_買掛締Fより必要なデータを取得した場合のBEGIN	
	
			/*------------------------------*/
			/* 買掛締年月日のデータを日付になおす  */
			/*------------------------------*/
			/* 買掛締年月日が月末日の場合 */
			IF RIGHT(@varKaikakeshime,2)='99'
				BEGIN
				SET @varKaikakeshime=LEFT(CONVERT(varchar,@varKaikakeshime),8) + '01'
				SET @varKaikakeshime=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@varKaikakeshime)) + '/' +
								CONVERT(varchar,DATEPART(mm,@varKaikakeshime)) + '/01'))
				SET @varKaikakeshime=CONVERT(varchar,DATEPART(yyyy,@varKaikakeshime)) + '/' + 
			 					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varKaikakeshime)),2) + '/' +
			 					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varKaikakeshime)),2)
				END
			ELSE	/* それ以外の場合 */
				BEGIN
				SET @varKaikakeshime=CONVERT(varchar,DATEPART(yyyy,@varKaikakeshime)) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varKaikakeshime)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varKaikakeshime)),2)
				END
			
			
			/*------------------------------------------------------------------------------*/
			/* 	★★前回の締情報が存在しない場合(買掛締年月日が算出した前回締日より前の日付)★★ 	*/
			/* 		→買掛締年月日～前回締日までの金額を集計、前回残高金額を算出する 		          */
			/* 	[前回の締情報が存在する場合(買掛締年月日=算出した前回締日の場合)は次のIF文を通らない]   */
			/*------------------------------------------------------------------------------*/
			IF @varShimebi>@varKaikakeshime
	
				BEGIN		--「前回の締情報が存在しない場合」のBEGIN	

				/* K_支払伝票HFのデータを集計 */
				SET @numShiharai=0
		
				SELECT 
					@numShiharai=SUM(伝票合計金額)
				FROM 
					K_支払伝票HF with(nolock)
				WHERE 
					企業CD=@KigyoCd
				AND 	仕入先CD=@numShiiresakiCd
				AND	支払日>CONVERT(varchar,DATEPART(yyyy,@varKaikakeshime)) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varKaikakeshime)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varKaikakeshime)),2)
				and	支払日<=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
				GROUP BY 
					企業CD, 仕入先CD
				
		
				/* S_仕入伝票HFのデータを集計 */
				SET @numShiire=0
				SET @numSyouhizei=0	
				
				SELECT 
					@numShiire=SUM(CASE 伝票区分 WHEN 1 THEN -1 ELSE 1 END * 伝票合計金額),
					@numSyouhizei=SUM(CASE 伝票区分 WHEN 1 THEN -1 ELSE 1 END * 伝票外税消費税金額) 
				FROM 
					S_仕入伝票HF with(nolock) 
				WHERE 
					企業CD=@KigyoCd
				AND 	仕入先CD=@numShiiresakiCd
				AND 	支払区分=0		/* 0:買掛 */
				AND	精算仕入日>CONVERT(varchar,DATEPART(yyyy,@varKaikakeshime)) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varKaikakeshime)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varKaikakeshime)),2)
				and  	精算仕入日<=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
				GROUP BY 
					企業CD, 仕入先CD

				
				/* NULLチェック */
				IF @numShiharai=NULL
					BEGIN
					SET @numShiharai=0
					END
				IF @numShiire=NULL
					BEGIN
					SET @numShiire=0
					END
				IF @numSyouhizei=NULL
					BEGIN
					SET @numSyouhizei=0
					END


				/* 前回残高金額を算出する */
				SET @numZenzandaka=@numZenzandaka+@numShiire+@numSyouhizei-@numShiharai
				

				END	--「前回の締情報が存在しない場合」のEND	
	
	
			END	--S_買掛締Fより必要なデータを取得した場合のEND


		/*----------------------------------------------------*/
		/* 	★★S_買掛締Fに必要なデータが存在しない場合★★     	    */
		/* 	→前回締日までの金額を集計	し、前回残高金額を算出する	    */
		/*----------------------------------------------------*/
		ELSE
	
			BEGIN		--S_買掛締Fに必要なデータが存在しない場合のBEGIN			
			
	/*追加 山村　Ver002 --------------------s*/	

			/* K_支払伝票HFのデータを集計  */
			SET @numShiharai=0
	
			SELECT 
				@numShiharai=SUM(伝票合計金額)
			FROM 
				K_支払伝票HF with(nolock) 
			WHERE 
				企業CD=@KigyoCd
			AND 	仕入先CD=@numShiiresakiCd
			AND	支払日<=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
			GROUP BY 
				企業CD, 仕入先CD
	
	
			/* S_仕入伝票HFのデータを集計  */
			SET @numShiire=0
			SET @numSyouhizei=0
			
			SELECT 
				@numShiire=SUM(CASE 伝票区分 WHEN 1 THEN -1 ELSE 1 END * 伝票合計金額),
				@numSyouhizei=SUM(CASE 伝票区分 WHEN 1 THEN -1 ELSE 1 END * 伝票外税消費税金額) 
			FROM 
				S_仕入伝票HF with(nolock) 
			WHERE 
				企業CD=@KigyoCd
			AND 	仕入先CD=@numShiiresakiCd
			AND 	支払区分=0		/* 0:買掛 */
			AND	精算仕入日<=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
			GROUP BY 
				企業CD, 仕入先CD
	
			
			/* NULLチェック */
			IF @numShiharai=NULL
				BEGIN
				SET @numShiharai=0
				END
			IF @numShiire=NULL
				BEGIN
				SET @numShiire=0
				END
			IF @numSyouhizei=NULL
				BEGIN
				SET @numSyouhizei=0
				END


			/* 前回残高金額を算出する */
			SET @numZenzandaka=0
			SET @numZenzandaka=@numShiire+@numSyouhizei-@numShiharai
	
	/*追加 山村　Ver002 --------------------e*/	


			END	--S_買掛締Fに必要なデータが存在しない場合のEND

		END		--締日に締情報が存在しない場合のEND

			
			
	/*-------------------------------------------------------------------------*/
	/* 	◆◆前回締日～対象日までの金額を集計し、税込仕入金額・残高金額を算出する◆◆      */
	/*-------------------------------------------------------------------------*/
	/* K_支払伝票HFのデータを集計  */
	SET @numShiharai=0

	SELECT 
		@numShiharai=SUM(伝票合計金額)
	FROM 
		K_支払伝票HF with(nolock) 
	WHERE 
		企業CD=@KigyoCd
	AND 	仕入先CD=@numShiiresakiCd
	AND	支払日>CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
	and	支払日<=CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@Taisyo)),2)
	GROUP BY 
		企業CD, 仕入先CD
	

	/* S_仕入伝票HFのデータを集計  */
	SET @numZeikomishiire=0
	SET @numZeinukishiire=0
	SET @numSyouhizei=0	
	
	SELECT 
		@numZeikomishiire=SUM(CASE 伝票区分 WHEN 1 THEN -1 ELSE 1 END * (伝票合計金額 + 伝票外税消費税金額 )),
		@numZeinukishiire=SUM(CASE 伝票区分 WHEN 1 THEN -1 ELSE 1 END * (伝票合計金額 - 伝票内税消費税金額)),
		@numSyouhizei=SUM(CASE 伝票区分 WHEN 1 THEN -1 ELSE 1 END * (伝票外税消費税金額 + 伝票内税消費税金額))
	FROM 
		S_仕入伝票HF with(nolock) 
		LEFT JOIN S_仕入伝票ｻﾌﾞHF with(nolock)
		ON  S_仕入伝票HF.企業CD = S_仕入伝票ｻﾌﾞHF.企業CD
		AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票ｻﾌﾞHF.企業伝票番号
	WHERE 
		S_仕入伝票HF.企業CD=@KigyoCd
	AND 	仕入先CD=@numShiiresakiCd
	AND 	支払区分=0		/* 0:買掛 */
	AND	精算仕入日>CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
	and  	精算仕入日<=CONVERT(varchar,DATEPART(yyyy,@Taisyo)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Taisyo)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@Taisyo)),2)
	GROUP BY 
		S_仕入伝票HF.企業CD, 仕入先CD


	/* NULLチェック */
	IF @numShiharai=NULL
		BEGIN
		SET @numShiharai=0
		END
	IF @numZeikomishiire=NULL
		BEGIN
		SET @numZeikomishiire=0
		END
	IF @numZeinukishiire=NULL
		BEGIN
		SET @numZeinukishiire=0
		END
	IF @numSyouhizei=NULL
		BEGIN
		SET @numSyouhizei=0
		END

	/* 残高管理区分=0(残高管理しない)場合は0をセット(前回残高金額,支払金額) */
	IF @numZandakaKanriKubun=0
		BEGIN
		SET @numZenzandaka=0
		SET @numShiharai=0
		END

	/* 残高金額を求める */
	SET @numZandaka=0
	SET @numZandaka=@numZenzandaka+@numZeikomishiire-@numShiharai
	    
	/*-------------------------*/
	/* SVK_買掛残高照会kにデータ追加 */
	/*-------------------------*/
	/* エラーコードをセット */
	SET @intError=99

	INSERT INTO 
		SVK_買掛残高照会k  ( 
		SESSIONID,
		作成日時,
	   	企業CD,
		支払先CD,
		支払先名,
		前回残高金額,
		支払金額,
		仕入金額,
		消費税金額,
		税込仕入金額,
		残高金額,
		仕入先CD )
	VALUES (
		@SessionID,		
		@SystemDate,		
		@KigyoCd,
		@varShiiresakiCd,
		@varShiiresakiNm,
		@numZenzandaka,
		@numShiharai,
		@numZeinukishiire,
		@numSyouhizei,
		@numZeikomishiire,
		@numZandaka,
		@numShiiresakiCd )
	

	IF @@error <> 0 GOTO ERROR_ROLLBACK
	

	/*----------------*/
	/* 次レコードの読込み */
	/*---------------*/
	FETCH NEXT FROM csrShiiresakiM 
	INTO	@numShiiresakiCd,
			@varShiiresakiNm,
			@numShime_Day,
			@numZandakaKanriKubun,
			@varShiiresakiCd
			
		
END	--「WHILE @@FETCH_STATUS <> -1」のEND


/* カーソルを閉じる */
CLOSE csrShiiresakiM

/* カーソルを削除 */
DEALLOCATE csrShiiresakiM


/*-------------------------*/
/* SVK_買掛残高照会k存在チェック  */
/*-------------------------*/
SET @numChkCd=0

SELECT
	@numChkCd=SVK_買掛残高照会k.企業CD
FROM 
	SVK_買掛残高照会k with(nolock) 
WHERE 
	SVK_買掛残高照会k.企業CD=@KigyoCd
AND 	SVK_買掛残高照会k.SESSIONID=@SessionID
AND	SVK_買掛残高照会k.作成日時=@SystemDate

IF @numChkCd=0
	BEGIN
	SET @intError=200
	IF @intError <> 0 GOTO ERROR_ROLLBACK
	END


/*----------------*/
/* 正常終了時の処理  */
/*----------------*/
RETURN 0 


/*--------------*/
/* エラー時の処理  */
/*-------------*/
ERROR_ROLLBACK:

RETURN @intError






