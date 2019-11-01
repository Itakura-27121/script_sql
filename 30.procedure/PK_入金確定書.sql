if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_入金確定書]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_入金確定書]
GO



SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO








/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PK_入金確定書
//  版数		: 003
//  機能概要	: WK_入金確定書HF、WK_入金確定書MF作成
//  引数		: 
//  戻り値	:
//  備考		:
//  更新履歴　	: 2001/02/19 Ver 001 by 中本
//  　　　　	: 2001/03/06 Ver 001 by 中本  M_仕入先参照部分をM_企業仕入先に変更
//  　　　　	: 2001/04/10 Ver 001 by 中本  支払区分=1(:現金)の仕入伝票は対象外とする
//  　　　　	: 2001/07/05 Ver 003 by 林田  @numShohizeiChoseiに0をｾｯﾄ
//  　　　　	: 2001/11/02 Revision 1.0.1 by 山村  支払日の計算の修正
//  　　　　	: 2001/11/16 Revision 2.0.1 by 宮城  店舗集計単位追加に伴う変更・修正
//		: 2002/04/09 Revision 2.0.2 by 宮城  対象期間の取得計算部修正
//		: 2006/09/13 Revision 6.9.13 by 安倍 前回残高の計算処理を削除(ただしコメントアウト)
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

CREATE     PROCEDURE PK_入金確定書
	@SessionID varchar(20)						/* セッションＩＤ */
	,@WkTime varchar(19)						/* 作成日時 */
	,@WkTime_sq varchar(21)						/* 作成日時シングルクォート付き */
	,@ShiiresakiCd int 							/* 企業CD */
	,@ShimeYm varchar(7)						/* 締年月 */
	,@KigyoData varchar(1600)					/* 仕入先CD（8）*/
	,@KigyoData_Meisai varchar(1600)			/* 明細有りの仕入先CD（8）*/
	,@KigyoData_Tenpo varchar(1600)			/* 店舗集計明細有りの仕入先CD（8）*/
	,@KigyoCnt numeric(4,0)						/* 該当仕入先件数 */
	,@KigyoCnt_Meisai numeric(4,0)				/* 該当仕入先（明細有り）件数 */
	,@KigyoCnt_Tenpo numeric(4,0)				/* 該当仕入先（店舗集計明細有り）件数 */
AS
SET NoCount ON

/*------------------------------------------------------------------------*/
/*                             ワーク定義                                 */
/*------------------------------------------------------------------------*/

DECLARE @numKigyoCd numeric(8,0)       		/* 企業CD */
DECLARE @numKigyoCd_SQL numeric(8,0)       	/* 企業CD */
DECLARE @vcrSessionID varchar(20)        	/* ｾｯｼｮﾝID */
DECLARE @vcrWkTime varchar(19)        		/* 作成日時 */
DECLARE @numShiiresakiCd numeric(8,0)       /* 仕入先CD */
DECLARE @vcrYubinNo varchar(8)        		/* 郵便番号 */
DECLARE @vcrJusho1 varchar(50)        		/* 住所1行目 */
DECLARE @vcrJusho2 varchar(50)        		/* 住所2行目 */
DECLARE @vcrShiiresakiNm varchar(50)        /* 仕入先名称 */
DECLARE @vcrDaihyoshaNm varchar(50)        	/* 代表者名 */
DECLARE @numShime_Day numeric(2,0)        	/* 締日 */
DECLARE @numShiharaisite numeric(1,0)       /* 支払サイト */
DECLARE @numShiharai_Day numeric(2,0)       /* 支払日 */
DECLARE @vcrJusho1_Jisha varchar(50)        /* 自社住所1行目 */
DECLARE @vcrJusho2_Jisha varchar(50)        /* 自社住所2行目 */
DECLARE @vcrNm_Jisha varchar(50)        	/* 自社名称 */
DECLARE @vcrTel_Jisha varchar(13)        	/* 自社電話番号 */

DECLARE @numZeinkaiZandaka numeric(10,0)	/* 前回残高 */
DECLARE @numShiharaigaku numeric(10,0)		/* 支払額 */
DECLARE @numShiiregaku numeric(10,0)		/* 仕入額 */
DECLARE @numShouhizeigaku numeric(10,0)		/* 消費税額 */
DECLARE @numZandaka numeric(10,0)			/* 当月買掛残高 */

DECLARE @numKigyoCd_WK numeric(8,0)       	/* 企業CD */
DECLARE @vcrSessionID_WK varchar(20)        /* ｾｯｼｮﾝID */
DECLARE @vcrWkTime_WK varchar(19)        	/* 作成日時 */
DECLARE @numShiiresakiCd_WK numeric(8,0)    /* 仕入先CD */
DECLARE @numGyoNo numeric(8,0)        		/* 行番号 */
DECLARE @vcrHiduke varchar(10)    			/* 日付 */
DECLARE @numDenpyoKbn numeric(1,0)       	/* 伝票区分 */
DECLARE @vcrDenpyoNo varchar(8)        		/* 伝票№ */
DECLARE @vcrTenpoNm varchar(50)        		/* 店舗名称 */

DECLARE @vcrShimebi varchar(10)    			/* 締日 */
DECLARE @dtmShimebi datetime    			/* 締日(date型) */
DECLARE @vcrShiharaibi varchar(10)    		/* 支払日 */
DECLARE @dtmShiharaibi datetime    			/* 支払日(date型) */

DECLARE @dtmShimebi_Before datetime    		/* 締日の1ヶ月前 */

DECLARE @numGetsumatsu numeric(2,0)    		/* 締日月末 */
SELECT @numGetsumatsu = 99

DECLARE @intMeisaiFlg int       			/* 明細有無フラグ */

DECLARE @agstrQuery nvarchar(4000)			/* SQL文 */
DECLARE @intIdx 			int				/* ループカウンタ */
DECLARE @intStart 			int				/* 開始文字位置 */
DECLARE @varWhere 			varchar(4000)	/* Where句 */

DECLARE @intIdx2 			int				/* ループカウンタ */
DECLARE @intPoorRow			int				/* 空行	*/							

DECLARE @numShohizeiChosei	numeric(8,0)	/* 消費税調整 */
DECLARE @SyohizeiGK			numeric(10,0)	/* 消費税合計 */		
DECLARE @intError			int				/* ｴﾗｰNO */
DECLARE @numSyouhizeiKubun		int
/*------------------------------------------------------------------------*/
/* 		    		    WK_入金確定書HF作成 			   		          */
/*------------------------------------------------------------------------*/

/* M_企業仕入先、M_企業から選択仕入先CDの情報を取得 */
SET @agstrQuery = 'DECLARE csrKigyoM CURSOR FOR ' + 
				  'SELECT M_企業.企業CD,VM_企業仕入先.所在地郵便番号,VM_企業仕入先.所在地1,VM_企業仕入先.所在地2,' + 
				  'VM_企業仕入先.仕入先名称,VM_企業仕入先.代表者名,VM_企業仕入先.締日,VM_企業仕入先.支払日,' +  
				  'VM_企業仕入先.支払ｻｲﾄ,M_企業.所在地1,M_企業.所在地2,M_企業.企業名称,M_企業.電話番号 ' + 
				  'FROM VM_企業仕入先 INNER JOIN M_企業 ON VM_企業仕入先.企業CD = M_企業.企業CD ' + 
				  'WHERE (((VM_企業仕入先.仕入先CD)=' + CONVERT(varchar,@ShiiresakiCd) + ') AND '

/* Where句作成	*/
SET @intIdx = 0
SET @intStart = 1
SET @varWhere = NULL

SET @numKigyoCd_SQL=CONVERT(numeric,SUBSTRING(@KigyoData,@intStart,8))			/* 企業CD取得 */
SET @varWhere = '(M_企業.企業CD =' + CONVERT(varchar,@numKigyoCd_SQL)
SET @intIdx = @intIdx + 1
SET @intStart =  @intStart + 8

WHILE @intIdx <= @KigyoCnt
BEGIN
	SET @numKigyoCd_SQL=CONVERT(numeric,SUBSTRING(@KigyoData,@intStart,8))		/* 企業CD取得 */
	SET @varWhere = @varWhere + ' OR M_企業.企業CD =' + CONVERT(varchar,@numKigyoCd_SQL)
	SET	@intIdx = @intIdx + 1
	SET @intStart = @intStart + 8
END

SET @agstrQuery = @agstrQuery +  @varWhere + '))'

EXEC(@agstrQuery)

/* カーソルのオープン */
OPEN csrKigyoM	

/* レコードデータの読込み */
FETCH NEXT FROM csrKigyoM 
      INTO	@numKigyoCd,
			@vcrYubinNo,
			@vcrJusho1,
			@vcrJusho2,
			@vcrShiiresakiNm,
			@vcrDaihyoshaNm,
			@numShime_Day,
			@numShiharai_Day,
			@numShiharaisite,
			@vcrJusho1_Jisha,
			@vcrJusho2_Jisha,
			@vcrNm_Jisha,
			@vcrTel_Jisha

/* 取得企業数が0の場合エラー */
IF @@FETCH_STATUS = -1 
	RETURN 100

/* トランザクション */
BEGIN TRANSACTION	

/* 取得企業数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	/* S_買掛締Fの情報取得 */
	SET @numZeinkaiZandaka = NULL
	SELECT 
		@numZeinkaiZandaka = 前月買掛残高,
		@numShiiregaku = 当月仕入高,
		@numShouhizeigaku = 当月仕入消費税高,
		@numShiharaigaku = 当月支払高,
		@numZandaka = 当月買掛残高
	FROM 
		S_買掛締F
	WHERE
		企業CD = @numKigyoCd AND
		仕入先CD = @ShiiresakiCd AND
		買掛締年月日 = CONVERT(varchar,@ShimeYm + '/' + Right('00'+ CONVERT(varchar,@numShime_Day),2))

	/* WK_入金確定書HFに登録 */
	IF @numZeinkaiZandaka IS NOT NULL
	BEGIN
		/* 締日を求める */
		IF @numShime_Day = 99 	/* 月末の場合 */
			BEGIN
				SET @dtmShimebi = DATEADD(d,-1,DATEADD(m,1,CONVERT(datetime,@ShimeYm + '/01')))
				SET @vcrShimebi = CONVERT(varchar,DATEPART(yyyy,@dtmShimebi)) + '/' + 
								  Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi)),2) + '/' + 
								  Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi)),2)
			END
		ELSE /* 月末以外の場合 */
			SET @vcrShimebi = @ShimeYm + '/' + Right('00'+ CONVERT(varchar,@numShime_Day),2)

		/* 支払日を求める  */
		IF @numShiharai_Day = 99 	/* 月末の場合 */
		/*	IF @numShime_Day = @numShiharai_Day 
				SET @dtmShiharaibi = DATEADD(d,-1,DATEADD(m,1+(@numShiharaisite+1),CONVERT(datetime,@ShimeYm + '/01')))
			ELSE*/
				SET @dtmShiharaibi = DATEADD(d,-1,DATEADD(m,1+@numShiharaisite,CONVERT(datetime,@ShimeYm + '/01')))
		ELSE	/* 月末以外の場合 */
		/*	IF @numShime_Day >= @numShiharai_Day
				SET @dtmShiharaibi = DATEADD(m,(@numShiharaisite+1),CONVERT(datetime,@ShimeYm + '/' + Right('00'+ CONVERT(varchar,@numShiharai_Day),2)))
			ELSE*/
				SET @dtmShiharaibi = DATEADD(m,@numShiharaisite,CONVERT(datetime,@ShimeYm + '/' + Right('00'+ CONVERT(varchar,@numShiharai_Day),2)))

		SET @vcrShiharaibi = CONVERT(varchar,DATEPART(yyyy,@dtmShiharaibi)) + '/' + 
						  Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShiharaibi)),2) + '/' + 
						  Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShiharaibi)),2)

		SET @intError = 0
		INSERT INTO WK_入金確定書HF(
			企業CD,SESSIONID,作成日時,
			仕入先CD,郵便番号,住所1行目,住所2行目,仕入先名称,代表者名,
			締日,支払日,
			前回残高,支払額,仕入額,消費税額,仕入合計額,今回支払額,
			自社住所1,自社住所2,自社名称,自社TEL							
		)VALUES(
			@numKigyoCd,@SessionID,@WkTime,
			@ShiiresakiCd,@vcrYubinNo,@vcrJusho1,@vcrJusho2,@vcrShiiresakiNm,@vcrDaihyoshaNm,
			@vcrShimebi,@vcrShiharaibi,
/*			@numZeinkaiZandaka,@numShiharaigaku,@numShiiregaku,@numShouhizeigaku,(@numShiiregaku + @numShouhizeigaku),@numZandaka,
*/			0,@numShiharaigaku,@numShiiregaku,@numShouhizeigaku,(@numShiiregaku + @numShouhizeigaku),@numZandaka,
			@vcrJusho1_Jisha,@vcrJusho2_Jisha,@vcrNm_Jisha,@vcrTel_Jisha
		)
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
	END 

	/*------------------------------------------------------------------------*/
	/* 		    		    WK_入金確定書MF作成 			   		          */
	/*------------------------------------------------------------------------*/
	/* 明細有りか？ */
	SET @intMeisaiFlg = 0
	IF @KigyoCnt_Meisai <> -1 
	BEGIN
		SET @intIdx = 0
		SET @intStart = 1
		WHILE ((@intIdx <= @KigyoCnt_Meisai) AND (@intMeisaiFlg = 0))
		BEGIN
			IF @numKigyoCd = CONVERT(numeric,SUBSTRING(@KigyoData_Meisai,@intStart,8))		/* 企業CD取得 */
				SET @intMeisaiFlg = 1
			SET	@intIdx = @intIdx + 1
			SET @intStart = @intStart + 8
		END
	END
	/* 店舗集計明細有りか？ */
	IF @KigyoCnt_Tenpo <> -1 
	BEGIN
		SET @intIdx = 0
		SET @intStart = 1
		WHILE ((@intIdx <= @KigyoCnt_Tenpo) AND (@intMeisaiFlg = 0))
		BEGIN
			IF @numKigyoCd = CONVERT(numeric,SUBSTRING(@KigyoData_Tenpo,@intStart,8))		/* 企業CD取得 */
			SET @intMeisaiFlg = 2
			SET	@intIdx = @intIdx + 1
			SET @intStart = @intStart + 8
		END
	END

	IF @intMeisaiFlg = 1 
		BEGIN
			/* 締日の1ヶ月前をセット 2002/04/09 修正 miyagi*/
	
					SET @dtmShimebi_Before = dateadd(d,-1,dateadd(m,-1,dateadd(d,1,@vcrShimebi)))  /* 締日の1ヶ月前 */

			/* 締日の1ヶ月前をセット 
			SET @dtmShimebi_Before = dateadd(m,-1,@vcrShimebi) */ /* 締日の1ヶ月前 */
/* del-sta 2006/09/13 by Abe */
			/*-------------------------------------*/
			/* 支払額を取得しWK_入金確定書MFに登録 */
			/*-------------------------------------*/
/*
			SET @intError = 0 
			INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,伝票番号,金額)  
			SELECT 
				企業CD,@SessionID,@WkTime,仕入先CD,0,0,支払日,0,伝票番号,伝票合計金額 
			FROM 
				K_支払伝票HF
			WHERE 
				企業CD = CONVERT(varchar,@numKigyoCd) AND 
				仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
				支払日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				支払日 <= (@vcrShimebi)
			
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/13 by Abe */

			/*----------------------------------------*/
			/* 仕入金額を取得しWK_入金確定書MFに登録  */
			/*----------------------------------------*/
			SET @intError = 0 
			INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,行番号,日付,伝票区分,
										伝票番号,店舗CD,店舗名称,区分,金額,消費税計算区分,消費税)  
			SELECT 
				S_仕入伝票HF.企業CD, @SessionID,@WkTime, S_仕入伝票HF.仕入先CD, 0, S_仕入伝票HF.精算仕入日,1, 
				S_仕入伝票HF.企業伝票番号,M_店舗.店舗CD, M_店舗.店舗名称, S_仕入伝票HF.伝票区分, 
				CASE 
					WHEN S_仕入伝票HF.伝票区分 = 1 THEN S_仕入伝票HF.伝票合計金額 * -1 
					ELSE S_仕入伝票HF.伝票合計金額 
				END
				,M_企業仕入先.消費税計算区分,
				CASE 
					WHEN S_仕入伝票HF.伝票区分 = 1 THEN CONVERT(varchar,S_仕入伝票HF.伝票外税消費税金額 * -1) 
					ELSE CONVERT(varchar,S_仕入伝票HF.伝票外税消費税金額) 
				END
			FROM 
				(S_仕入伝票HF INNER JOIN M_店舗 ON (S_仕入伝票HF.企業CD = M_店舗.企業CD) AND 
				(S_仕入伝票HF.店舗CD = M_店舗.店舗CD)) INNER JOIN M_企業仕入先 ON 
				(S_仕入伝票HF.企業CD = M_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD)
			WHERE 
				S_仕入伝票HF.企業CD = CONVERT(varchar,@numKigyoCd) AND 
				S_仕入伝票HF.仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
				S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND
 				S_仕入伝票HF.伝票区分 <> 2 AND
				S_仕入伝票HF.支払区分 <> 1
			
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
	
			/*----------------------------------------------------*/
			/*  日計、支払額をWK_入金確定書MFに登録 			  */
			/*----------------------------------------------------*/
			SET @intError = 0 
			INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,
										伝票番号,金額,消費税計算区分,消費税)  
			SELECT 
				企業CD, SESSIONID,作成日時, 仕入先CD,9999, 0, 日付, 伝票区分, 
				CASE
					WHEN 伝票区分 = 0 THEN '支払額'
					WHEN 伝票区分 = 1 THEN '日　計'
				END
				, CONVERT(varchar,Sum(CONVERT(numeric,金額))), 消費税計算区分,CONVERT(varchar,Sum(CONVERT(numeric,消費税)))
			FROM 
				WK_入金確定書MF
			WHERE 
				企業CD = CONVERT(varchar,@numKigyoCd) AND 
				SESSIONID = @SessionID AND
				作成日時 = @WkTime AND
				仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
				日付 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				日付 <= (@vcrShimebi)
/* add-sta 2006/09/13 by Abe */
				/* 支払額の計算は行わない */
				and 伝票区分 = 1
/* add-end 2006/09/13 by Abe */
			GROUP BY 
				企業CD, SESSIONID,作成日時, 仕入先CD, 日付, 伝票区分, 消費税計算区分
			
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK

			/*----------------------------------------------------*/
			/* 仕入合計の消費税に消費税調整分を加算　　　         */
			/*----------------------------------------------------*/
			/* S_仕入伝票HFより伝票外税消費税金額を取得 */
			SET @intError = 0
			SET @numShohizeiChosei=0

/* del-sta 2006/09/26 by Abe */
/*
			SELECT 
				@numShohizeiChosei = Sum(S_仕入伝票HF.伝票外税消費税金額)
			FROM 
				(S_仕入伝票HF  INNER JOIN VM_企業仕入先 ON 
				S_仕入伝票HF.企業CD = VM_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = VM_企業仕入先.仕入先CD)
			WHERE 
				S_仕入伝票HF.企業CD = CONVERT(varchar,@numKigyoCd) AND 
				S_仕入伝票HF.仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
				S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND
 				S_仕入伝票HF.伝票区分 = 2 AND
				S_仕入伝票HF.支払区分 <> 1
			GROUP BY 
				S_仕入伝票HF.企業CD, S_仕入伝票HF.仕入先CD

			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/26 by Abe */

			/*----------------------------------------------------*/
			/* 仕入合計、支払合計をWK_入金確定書MFに登録          */
			/*----------------------------------------------------*/
			SET @intError = 0 
			INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,
										伝票番号,金額,消費税計算区分,消費税)  
			SELECT 
				企業CD, SESSIONID,作成日時, 仕入先CD, 9999,8888, '9999/99/99', 伝票区分, 
				CASE 
					WHEN 伝票番号 = '支払額' THEN '支払合計' 
					WHEN 伝票番号 = '日　計' THEN '仕入合計'
				END
				, 
				CONVERT(varchar,Sum(CONVERT(numeric,金額))), 消費税計算区分,CONVERT(varchar,Sum(CONVERT(numeric,消費税)) + @numShohizeiChosei)
			FROM 
				WK_入金確定書MF
			WHERE
				企業CD = CONVERT(varchar,@numKigyoCd) AND 
				SESSIONID = @SessionID AND
				作成日時 = @WkTime AND
				仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
				日付 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
						 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
				日付 <= (@vcrShimebi) AND
				(伝票番号 = '支払額' OR 伝票番号 = '日　計') 
			GROUP BY 
				企業CD, SESSIONID,作成日時, 仕入先CD, 伝票区分, 伝票番号, 消費税計算区分

			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK

/* del-sta 2006/09/13 by Abe */
			/*----------------------------------------------------*/
			/* WK_入金確定書HFの前回残高をWK_入金確定書MFに登録   */
			/*----------------------------------------------------*/
/*
			SET @intError = 0
			INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,
										伝票番号,消費税計算区分,消費税)  
			VALUES(
				@numKigyoCd,@SessionID,@WkTime,@ShiiresakiCd,0,0,'0000/00/00', 0, '0', 0,'前回残高')

			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/13 by Abe */

		END
	IF  @intMeisaiFlg = 2
	BEGIN
		/* 締日の1ヶ月前をセット 2002/01/23 修正 miyagi*/

				SET @dtmShimebi_Before = dateadd(d,-1,dateadd(m,-1,dateadd(d,1,@vcrShimebi)))  /* 締日の1ヶ月前 */

		/* 締日の1ヶ月前をセット 
		SET @dtmShimebi_Before = dateadd(m,-1,@vcrShimebi)*/  /* 締日の1ヶ月前 */
/* del-sta 2006/09/13 by Abe */
		/*-------------------------------------*/
		/* 支払額を取得しWK_入金確定書MFに登録 */
		/*-------------------------------------*/
/*
		SET @intError = 0 
		INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,伝票番号,金額)  
		SELECT 
			企業CD,@SessionID,@WkTime,仕入先CD,0,0,支払日,0,伝票番号,伝票合計金額 
		FROM 
			K_支払伝票HF
		WHERE 
			企業CD = CONVERT(varchar,@numKigyoCd) AND 
			仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
			支払日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			支払日 <= (@vcrShimebi)
		
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/13 by Abe */

		/*----------------------------------------*/
		/* 仕入金額を取得しWK_入金確定書MFに登録  */
		/*----------------------------------------*/
		SET @intError = 0 
		INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,行番号,日付,伝票区分,
									伝票番号,店舗CD,店舗名称,区分,金額,消費税計算区分,消費税)  
		SELECT 企業CD,@SessionID,@WkTime,仕入先CD,0,'1111/11/11',1
			,0,店舗CD,店舗名称,0,SUM(合計金額),消費税計算区分,CONVERT(varchar,SUM(消費税))
		FROM(
		SELECT 
			S_仕入伝票HF.企業CD,  S_仕入伝票HF.仕入先CD, 
			M_店舗.店舗CD, M_店舗.店舗名称, S_仕入伝票HF.伝票区分, 
			CASE 
				WHEN S_仕入伝票HF.伝票区分 = 1 THEN SUM(S_仕入伝票HF.伝票合計金額 * -1) 
				ELSE SUM(S_仕入伝票HF.伝票合計金額) 
			END AS 合計金額
			,消費税計算区分,
			CASE 
				WHEN S_仕入伝票HF.伝票区分 = 1 THEN SUM(S_仕入伝票HF.伝票外税消費税金額 * -1) 
				ELSE SUM(S_仕入伝票HF.伝票外税消費税金額)
			END AS 消費税
		FROM 
			(S_仕入伝票HF INNER JOIN M_店舗 ON (S_仕入伝票HF.企業CD = M_店舗.企業CD) AND 
			(S_仕入伝票HF.店舗CD = M_店舗.店舗CD)) INNER JOIN M_企業仕入先 ON 
			(S_仕入伝票HF.企業CD = M_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD)
		WHERE 
			S_仕入伝票HF.企業CD = CONVERT(varchar,@numKigyoCd) AND 
			S_仕入伝票HF.仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
			S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND
			S_仕入伝票HF.支払区分 <> 1
/* add-sta 2006/09/26 by Abe */
			and S_仕入伝票HF.伝票区分 <> 2
/* add-end 2006/09/26 by Abe */
		GROUP BY 
			S_仕入伝票HF.企業CD, S_仕入伝票HF.仕入先CD, S_仕入伝票HF.伝票区分,
			M_店舗.店舗CD, M_店舗.店舗名称,消費税計算区分)  AS TBL 
		GROUP BY 店舗CD,企業CD,仕入先CD,店舗CD,店舗名称,消費税計算区分

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK

/* del-sta 2006/09/13 by Abe */
		/*----------------------------------------------------*/
		/*  日計、支払額をWK_入金確定書MFに登録 			  */
		/*----------------------------------------------------*/
/*
		SET @intError = 0 
		INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,
									伝票番号,金額,消費税計算区分,消費税)  
		SELECT 
			企業CD, SESSIONID,作成日時, 仕入先CD,9999, 9999, 日付, 0, 
			 '支払額'
			, CONVERT(varchar,Sum(CONVERT(numeric,金額))), 消費税計算区分,CONVERT(varchar,Sum(CONVERT(numeric,消費税)))
		FROM 
			WK_入金確定書MF
		WHERE 
			企業CD = CONVERT(varchar,@numKigyoCd) AND 
			SESSIONID = @SessionID AND
			作成日時 = @WkTime AND
			仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
			日付 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			日付 <= (@vcrShimebi) AND 伝票区分 = 0
		GROUP BY 
			企業CD, SESSIONID,作成日時, 仕入先CD, 日付,  消費税計算区分
		
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/13 by Abe */

		/*----------------------------------------------------*/
		/* 仕入合計の消費税に消費税調整分を加算　　　         */
		/*----------------------------------------------------*/
		/* S_仕入伝票HFより伝票外税消費税金額を取得 */
		SET @intError = 0
		SET @numShohizeiChosei=0

/* del-sta 2006/09/26 by Abe */
/*
		SELECT 
			@numShohizeiChosei = Sum(S_仕入伝票HF.伝票外税消費税金額)
		FROM 
			(S_仕入伝票HF  INNER JOIN VM_企業仕入先 ON 
			S_仕入伝票HF.企業CD = VM_企業仕入先.企業CD AND S_仕入伝票HF.仕入先CD = VM_企業仕入先.仕入先CD)
		WHERE 
			S_仕入伝票HF.企業CD = CONVERT(varchar,@numKigyoCd) AND 
			S_仕入伝票HF.仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
			S_仕入伝票HF.精算仕入日 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			S_仕入伝票HF.精算仕入日 <= (@vcrShimebi) AND
				S_仕入伝票HF.伝票区分 = 2 AND
			S_仕入伝票HF.支払区分 <> 1
		GROUP BY 
			S_仕入伝票HF.企業CD, S_仕入伝票HF.仕入先CD
*/
/* del-end 2006/09/26 by Abe */

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
		/*----------------------------------------------------*/
		/* 消費税計算区分取得						  */
		/*----------------------------------------------------*/
		SET @intError = 0
		SET @numSyouhizeiKubun=0
		SELECT 
			@numSyouhizeiKubun = VM_企業仕入先.消費税計算区分
		FROM 
			VM_企業仕入先
		WHERE 
			VM_企業仕入先.企業CD = CONVERT(varchar,@numKigyoCd) AND 
			VM_企業仕入先.仕入先CD = CONVERT(varchar,@ShiiresakiCd)
		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
		/*----------------------------------------------------*/
		/* 仕入合計、支払合計をWK_入金確定書MFに登録          */
		/*----------------------------------------------------*/
		SET @intError = 0 
		INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,
									伝票番号,金額,消費税計算区分,消費税)  
		SELECT 
			企業CD, SESSIONID,作成日時, 仕入先CD, 9999,9999, '9999/99/99', 伝票区分, 
			CASE 
				WHEN 伝票区分 = 0 THEN '支払合計' 
				WHEN 伝票区分 = 1 THEN '仕入合計'
			END
			, 
			CONVERT(varchar,Sum(CONVERT(numeric,金額))), @numSyouhizeiKubun,CONVERT(varchar,Sum(CONVERT(numeric,消費税)))
		FROM 
			WK_入金確定書MF
		WHERE
			企業CD = CONVERT(varchar,@numKigyoCd) AND 
			SESSIONID = @SessionID AND
			作成日時 = @WkTime AND
			仕入先CD = CONVERT(varchar,@ShiiresakiCd) AND
			((日付 > (CONVERT(varchar,DATEPART(yyyy,@dtmShimebi_Before)) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(mm,@dtmShimebi_Before)),2) + '/' + 
					 Right('00'+ CONVERT(varchar,DATEPART(dd,@dtmShimebi_Before)),2))  AND 
			日付 <= @vcrShimebi AND 伝票番号 = '支払額') OR 日付 = '1111/11/11')
		GROUP BY 
			企業CD, SESSIONID,作成日時, 仕入先CD, 伝票区分

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK

/* del-sta 2006/09/13 by Abe */
		/*----------------------------------------------------*/
		/* WK_入金確定書HFの前回残高をWK_入金確定書MFに登録   */
		/*----------------------------------------------------*/
/*
		SET @intError = 0
		INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,
									伝票番号,消費税計算区分,消費税)  
		VALUES(
			@numKigyoCd,@SessionID,@WkTime,@ShiiresakiCd,0,0,'0000/00/00', 0, '0', 0,'前回残高')

		SET @intError = @@error 
		IF @intError <> 0 GOTO ERROR_ROLLBACK
*/
/* del-end 2006/09/13 by Abe */
	END
	IF  @intMeisaiFlg = 0
	BEGIN
		/*------------------------------------------------------------------------*/
		/* 		　   		 明細無しの仕入先は空行を32行追加 	 		          */
		/*------------------------------------------------------------------------*/
			SET @intIdx2 = 1
			WHILE @intIdx2 <= 32
			BEGIN
				SET @intError = 0
				INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,伝票番号)  
				VALUES(
					@numKigyoCd,@SessionID,@WkTime,@ShiiresakiCd,9999,@intIdx2,'0000/00/00', 9, '0'
				)
				SET	@intIdx2 = @intIdx2 + 1
			
				SET @intError = @@error 
				IF @intError <> 0 GOTO ERROR_ROLLBACK

			END
		END

	/* レコードデータの読込み */
	FETCH NEXT FROM csrKigyoM 
	      INTO	@numKigyoCd,
				@vcrYubinNo,
				@vcrJusho1,
				@vcrJusho2,
				@vcrShiiresakiNm,
				@vcrDaihyoshaNm,
				@numShime_Day,
				@numShiharai_Day,
				@numShiharaisite,
				@vcrJusho1_Jisha,
				@vcrJusho2_Jisha,
				@vcrNm_Jisha,
				@vcrTel_Jisha
END	

/* カーソルを閉じる */
Close csrKigyoM
	
/* カーソルを削除 */
DEALLOCATE csrKigyoM

/*------------------------------------------------------------------------*/
/* 		   		 明細有りの企業の行数を（32＊X）行にする 		          */
/*------------------------------------------------------------------------*/
IF @KigyoCnt_Meisai <> -1 OR @KigyoCnt_Tenpo <> -1
BEGIN
	SET @agstrQuery = NULL
	SET @agstrQuery = 'DECLARE csrMF CURSOR FOR ' + 
					  'SELECT 企業CD,SESSIONID,作成日時,仕入先CD,行番号,日付,伝票区分,伝票番号 ' + 
					  'FROM WK_入金確定書MF ' + 
					  'WHERE 仕入先CD = ' + CONVERT(varchar,@ShiiresakiCd) + ' AND ' +  
					  'SESSIONID = ' + @SessionID  + ' AND ' + 
					  '作成日時 = ' + @WkTime_sq  + ' AND ' 
	
	/* Where句作成	*/
	SET @intIdx = 0
	SET @intStart = 1
	SET @varWhere = NULL
	
	IF @KigyoCnt_Meisai <> -1
	BEGIN
		SET @numKigyoCd_SQL=CONVERT(numeric,SUBSTRING(@KigyoData_Meisai,@intStart,8))			/* 企業CD取得 */
		SET @varWhere = '(企業CD =' + CONVERT(varchar,@numKigyoCd_SQL)
		SET @intIdx = @intIdx + 1
		SET @intStart =  @intStart + 8
		
		WHILE @intIdx <= @KigyoCnt_Meisai
		BEGIN
			SET @numKigyoCd_SQL=CONVERT(numeric,SUBSTRING(@KigyoData_Meisai,@intStart,8))		/* 企業CD取得 */
			SET @varWhere = @varWhere + ' OR 企業CD =' + CONVERT(varchar,@numKigyoCd_SQL)
			SET	@intIdx = @intIdx + 1
			SET @intStart = @intStart + 8
		END
		IF @KigyoCnt_Tenpo <> -1
		BEGIN
			SET @intIdx = 0
			SET @intStart = 1
			WHILE @intIdx <= @KigyoCnt_Tenpo
			BEGIN
				SET @numKigyoCd_SQL=CONVERT(numeric,SUBSTRING(@KigyoData_Tenpo,@intStart,8))		/* 企業CD取得 */
				SET @varWhere = @varWhere + ' OR 企業CD =' + CONVERT(varchar,@numKigyoCd_SQL)
				SET	@intIdx = @intIdx + 1
				SET @intStart = @intStart + 8
			END
		END
	END	
	IF @KigyoCnt_Meisai = -1
	BEGIN
		IF @KigyoCnt_Tenpo <> -1
		BEGIN
			SET @numKigyoCd_SQL=CONVERT(numeric,SUBSTRING(@KigyoData_Tenpo,@intStart,8))			/* 企業CD取得 */
			SET @varWhere = '(企業CD =' + CONVERT(varchar,@numKigyoCd_SQL)
			SET @intIdx = @intIdx + 1
			SET @intStart =  @intStart + 8
			WHILE @intIdx <= @KigyoCnt_Tenpo
			BEGIN
				SET @numKigyoCd_SQL=CONVERT(numeric,SUBSTRING(@KigyoData_Tenpo,@intStart,8))		/* 企業CD取得 */
				SET @varWhere = @varWhere + ' OR 企業CD =' + CONVERT(varchar,@numKigyoCd_SQL)
				SET	@intIdx = @intIdx + 1
				SET @intStart = @intStart + 8
			END
		END
	END

	SET @agstrQuery = @agstrQuery +  @varWhere + ') ' + 'ORDER BY 企業CD,SESSIONID,作成日時,仕入先CD,日付,伝票区分,伝票番号'	
	
	EXEC(@agstrQuery)
	
	/* カーソルのオープン */
	OPEN csrMF	
	
	/* レコードデータの読込み */
	SET @intError = 0 
	FETCH NEXT FROM csrMF 
	      INTO	@numKigyoCd,
				@vcrSessionID,
				@vcrWkTime,
				@numShiiresakiCd,
				@numGyoNo,
				@vcrHiduke,
				@numDenpyoKbn,
				@vcrDenpyoNo
	
	/* 取得企業数が0の場合エラー */
	IF @@FETCH_STATUS = -1 GOTO ERROR_ROLLBACK
	
	/* 取得企業数分繰り返す */
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		SET @numKigyoCd_WK = @numKigyoCd 
		SET @vcrSessionID_WK = @vcrSessionID 
		SET @vcrWkTime_WK = @vcrWkTime 
		SET @numShiiresakiCd_WK = @numShiiresakiCd 
		SET @intIdx2 = 1
		SET @intPoorRow = 0
	
		/* 存在する行に行番号を更新 */
		WHILE @numKigyoCd_WK = @numKigyoCd AND
			  @vcrSessionID_WK = @vcrSessionID AND
			  @vcrWkTime_WK = @vcrWkTime AND
			  @numShiiresakiCd_WK = @numShiiresakiCd  AND
			  @@FETCH_STATUS <> -1	 
		BEGIN
			SET @numKigyoCd_WK = @numKigyoCd 
			SET @vcrSessionID_WK = @vcrSessionID 
			SET @vcrWkTime_WK = @vcrWkTime 
			SET @numShiiresakiCd_WK = @numShiiresakiCd 
			
		/*	SET @intError = 0
			UPDATE 
				WK_入金確定書MF 
			SET 
				行番号 = @intIdx2
			WHERE
				企業CD = @numKigyoCd AND
				SESSIONID = @vcrSessionID AND  
				作成日時 = @vcrWkTime AND  
				仕入先CD = @numShiiresakiCd AND
	 			日付 = @vcrHiduke AND
				伝票区分 = @numDenpyoKbn AND
	 			伝票番号 = @vcrDenpyoNo
		
			SET @intError = @@error 
			IF @intError <> 0 GOTO ERROR_ROLLBACK */
	
			FETCH NEXT FROM csrMF 
		      INTO	@numKigyoCd,
					@vcrSessionID,
					@vcrWkTime,
					@numShiiresakiCd,
					@numGyoNo,
					@vcrHiduke,
					@numDenpyoKbn,
					@vcrDenpyoNo
			SET @intIdx2 = @intIdx2 + 1
		END
	
		/* 32の倍数になるよう空行を登録 */
		SET @intIdx2 = @intIdx2 - 1
		IF 32 - (@intIdx2 - (@intIdx2/32) * 32) <> 32 
		BEGIN
			SET @intPoorRow = 32 - (@intIdx2 - (@intIdx2/32) * 32) + @intIdx2
			SET @intIdx2 = @intIdx2 + 1
			WHILE @intIdx2 <= @intPoorRow
			BEGIN
				SET @intError = 0
				INSERT INTO WK_入金確定書MF(企業CD,SESSIONID,作成日時,仕入先CD,店舗CD,行番号,日付,伝票区分,伝票番号)  
				VALUES(
					@numKigyoCd_WK,@vcrSessionID_WK,@vcrWkTime_WK,@numShiiresakiCd_WK,9999,@intIdx2,'0000/00/00', 9, '0'
				)
				SET	@intIdx2 = @intIdx2 + 1
	
				SET @intError = @@error 
				IF @intError <> 0 GOTO ERROR_ROLLBACK
	
			END 
		END
	
	END
	
	/* カーソルを閉じる */
	Close csrMF
		
	/* カーソルを削除 */
	DEALLOCATE csrMF
END
	
/*------------------------------------------------------------------------*/
/* 		正常終了時の処理												  */
/*------------------------------------------------------------------------*/
/* コミット */
COMMIT TRANSACTION		
RETURN @@error 


/*------------------------------------------------------------------------*/
/* 		エラー時の処理													  */
/*------------------------------------------------------------------------*/
ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION	

RETURN @@error 








GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

