if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_支払予定照会]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_支払予定照会]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/*☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆*/
/*   関数名     : PK_支払予定照会                                               */
/*   版数       : 001                                                           */
/*   機能概要   : 支払予定表(GKR020)の表示                                      */
/*   引数       : @KigyoCd int      (IN):企業コード                             */
/*              : @SessionID str    (IN):SESSIONID                              */
/*              : @SystemDate str   (IN):システム日付                           */
/*              : @YoteiFrom str    (IN):支払予定日From                         */
/*              : @YoteiTo str      (IN):支払予定日To                           */
/*              : @HyoujiCd int     (IN):優先出力コード                         */
/*   戻り値     : 無し                                                          */
/*   備考       :                                                               */
/*   更新履歴   : ????/??/?? Ver 001 新規作成 by ???                            */
/*              : 2006/06/20 Ver 6.6.20 優先出力コード、表示順の追加            */
/*                                      処理単位でのステータスアップ追加        */
/*                                      WZ_操作監視履歴への出力追加             */
/*                                      by T.Yoshimura                          */
/*☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆*/

CREATE         PROCEDURE PK_支払予定照会
		@KigyoCd numeric(8,0),		/* 企業CD */
		@SessionID varchar(20),		/* SESSIONID */
		@SystemDate varchar(19),		/* システム日付 */
		@YoteiFrom varchar(10),		/* 支払予定日From */
/* 2006/06/19 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* 		@YoteiTo varchar(10) */		/* 支払予定日To */
		@YoteiTo varchar(10),		/* 支払予定日To */
		@HyoujiCd numeric(1,0)		/* 優先出力コード */
/* 2006/06/19 Ver 6.6.20 by T.Yoshimura----END */
AS


SET NoCount ON


/********************/
/*            定義             */
/********************/

/* データチェック用変数 */
DECLARE @numChkCd numeric(8,0)		/* マスタ・ファイル存在チェック用CD */
DECLARE @intFlg int					/* 残高金額存在チェック用フラグ */

/* 残高金額用変数 */
DECLARE @numZenzandaka numeric(12,0)		/* 前回残高金額(S_買掛締Fデータ取得＆算出用) */
DECLARE @numZandaka numeric(12,0)		/* 残高金額(算出用) */

/* M_企業仕入先カーソル用変数 */
DECLARE @numShiiresakiCd numeric(8,0)		/* 仕入先CD */
DECLARE @varShiiresakiNm varchar(30)		/* 仕入先略称 */
DECLARE @numShime_Day numeric(2,0)		/* 締日 */
DECLARE @numShiharaisite numeric(1,0)		/* 支払サイト */
DECLARE @numShiharai_Day numeric(2,0)		/* 支払日 */
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----BEGIN */
DECLARE @varJishashiiresCd varchar(8)		/* 自社仕入先CD */
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----END */

/* 日付算出用変数 */
DECLARE @varShiharaiyotei varchar(10)		/* 支払予定日 */
DECLARE @varShimebi varchar(10)			/* 締日 */
DECLARE @varShiireFrom varchar(10)		/* 仕入期間From */
DECLARE @varGetsumatsu varchar(10)		/* 月末日 */
DECLARE @varDummyKaikake varchar(10)		/* ダミー買掛締年月日 */
DECLARE @varDay varchar(10)			/* 加算処理日付（支払予定日Fromに1ヵ月ずつ加算） */

/* S_買掛締Fデータ取得用変数 */
DECLARE @varKaikakeshime varchar(10)		/* 買掛締年月日 */
DECLARE @numTouzandaka numeric(10,0)		/* 当月買掛残高 */

/* S_仕入伝票HFデータ取得用変数 */
DECLARE @numShiire numeric(10,0)		/* 仕入金額 */
DECLARE @numSyouhizei numeric(10,0)		/* 消費税金額 */

/* K_支払伝票HFデータ取得用変数 */
DECLARE @numShiharai numeric(10,0)		/* 支払金額 */

/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* レポート表示項目用変数 */
DECLARE @varShiharaisakiCd varchar(8)		/* 支払先CD */
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----END */

/* その他の変数 */
DECLARE @intError int				/* エラーコード */


/********************/
/*            処理             */
/********************/


/*----------------------*/
/* M_企業仕入先存在チェック  */
/*----------------------*/
SET @numChkCd=0

SELECT
	@numChkCd=M_企業仕入先.仕入先CD
FROM 
	M_企業仕入先 
WHERE 
	M_企業仕入先.企業CD=@KigyoCd

IF @numChkCd=0
	RETURN 100


/*------------------------*/
/* M_企業仕入先のデータを取得  */
/*------------------------*/
DECLARE csrShiiresakiM CURSOR FOR
SELECT
	M_企業仕入先.仕入先CD,
	M_企業仕入先.仕入先略称,
	M_企業仕入先.締日,
	M_企業仕入先.支払サイト,
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* 	M_企業仕入先.支払日 */
	M_企業仕入先.支払日,
	M_企業仕入先.自社仕入先CD
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----END */
FROM 
	M_企業仕入先 
WHERE 
	M_企業仕入先.企業CD=@KigyoCd
ORDER BY 
	M_企業仕入先.仕入先CD


/* カーソルのオープン */
OPEN csrShiiresakiM

/* レコードデータの読込み */
FETCH NEXT FROM csrShiiresakiM 
INTO		@numShiiresakiCd,
		@varShiiresakiNm,
		@numShime_Day,
		@numShiharaisite,
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* 		@numShiharai_Day */
		@numShiharai_Day,
		@varJishashiiresCd
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----END */


/* トランザクション */
BEGIN TRANSACTION


/* 取得レコード数分繰り返す */
WHILE @@FETCH_STATUS <> -1

BEGIN		--「WHILE @@FETCH_STATUS <> -1」のBEGIN
	

	
	/* 残高金額存在チェック用フラグを「0」にセット */
	SET @intFlg=0

	/* 前回残高金額を「0」にセット */
	SET @numZenzandaka=0

	/* 支払予定日のデータをクリア */
	SET @varShiharaiyotei=NULL
	
	/* 加算処理日付のデータをクリア */
	SET @varDay=NULL
 
	/* 支払予定日を求める */
	IF @numShiharai_Day=99	 	/* 月末の場合 */
		BEGIN
		SET @varShiharaiyotei=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@YoteiFrom)) + '/' + 
						CONVERT(varchar,DATEPART(mm,@YoteiFrom)) + '/01'))
		SET @varShiharaiyotei=CONVERT(varchar,DATEPART(yyyy,@varShiharaiyotei)) + '/' + 
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiharaiyotei)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiharaiyotei)),2)	
		END
	ELSE	/* 月末以外の場合 */
		BEGIN
		SET @varShiharaiyotei=CONVERT(varchar,DATEPART(yyyy,@YoteiFrom)) + '/' + 
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@YoteiFrom)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,@numShiharai_Day),2)
		END
	

	/*--------------------------*/
	/* ループカウンタにデータをセットする  */
	/*--------------------------*/
	SET @varShiharaiyotei=CONVERT(varchar,DATEPART(yyyy,@varShiharaiyotei)) + '/' + 
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiharaiyotei)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiharaiyotei)),2)
	SET @YoteiTo=CONVERT(varchar,DATEPART(yyyy,@YoteiTo)) + '/' +
				RIGHT('00' + CONVERT(varchar,DATEPART(mm,@YoteiTo)),2) + '/' +
				RIGHT('00' + CONVERT(varchar,DATEPART(dd,@YoteiTo)),2)
	SET @varDay=CONVERT(varchar,DATEPART(yyyy,@YoteiFrom)) + '/' +
				RIGHT('00' + CONVERT(varchar,DATEPART(mm,@YoteiFrom)),2) + '/' +
				RIGHT('00' + CONVERT(varchar,DATEPART(dd,@YoteiFrom)),2)


	/*---------------------------------------------------------------------------*/
	/* 		★★算出した支払予定日<=支払予定日Toの間繰り返す★★ 	  	  	     */
	/* 	[支払予定日>支払予定日Toの場合は次のループを通らず、M_企業仕入先の次レコードを読む]  */
	/*---------------------------------------------------------------------------*/
	WHILE @varShiharaiyotei <= @YoteiTo 

	BEGIN		--ループのBEGIN
		

	/*--------------------------------------------------------------------*/
	/* 		★★算出した支払予定日>=支払予定日Fromの場合★★ 	  	  	   */
	/* →締日・仕入期間等の必要なデータを算出し、S_買掛締F等のファイルよりデータを取得する */
	/* 	[支払予定日<支払予定日Fromの場合は範囲指定外なので次のIF文を通らない]  	   */
	/*--------------------------------------------------------------------*/
	IF @varShiharaiyotei >= @YoteiFrom

		BEGIN		--算出した支払予定日>=支払予定日FROMの場合のBEGIN
		
		/* 締日を求める */
		IF @numShime_Day=99		/* 月末の場合 */
			BEGIN
			/* 支払サイトが0の場合 */
			IF @numShiharaisite=0
				BEGIN
				SET @varShimebi=DATEADD(d,-1,dateadd(m,1,CONVERT(varchar,DATEPART(yyyy,@varDay)) + '/' +
						  	CONVERT(varchar,DATEPART(mm,@varDay)) + '/01'))
				SET @varShimebi=CONVERT(varchar,DATEPART(yyyy,@varShimebi))  + '/' +
						 	 RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' + 
						 	 RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
				END
			ELSE	/* それ以外の場合 */
				BEGIN
				SET @varShimebi=DATEADD(m,-@numShiharaisite,@varDay)
				SET @varShimebi=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
							  CONVERT(varchar,DATEPART(mm,@varShimebi)) + '/01'))
				SET @varShimebi=CONVERT(varchar,DATEPART(yyyy,@varShimebi))  + '/' +
							  RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' + 
							  RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
				END
		
			/* 仕入期間Fromを求める(前月の締日の次の日) */
			SET @varShiireFrom=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
						  CONVERT(varchar,DATEPART(mm,@varShimebi)) + '/01'
			SET @varShiireFrom=CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' +
						  RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' +
						  RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)				
			END

		ELSE	/* 月末以外の場合 */
			BEGIN
			SET @varShimebi=DATEADD(m,-@numShiharaisite,@varDay)
			SET @varShimebi=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
						  RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' + 
						  RIGHT('00' + CONVERT(varchar,@numShime_Day),2)

			/* 仕入期間Fromを求める(前月の締日の次の日) */
			SET @varShiireFrom=DATEADD(d,1,DATEADD(m,-1,@varShimebi))
			SET @varShiireFrom=CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)
			END
	

		/*------------------------*/
		/* ダミーの買掛締年月日を求める */
		/*------------------------*/
		/*月末日を算出 */
		SET @varGetsumatsu=NULL
		SET @varGetsumatsu=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
						CONVERT(varchar,DATEPART(mm,@varShimebi)) + '/01'))
		SET @varGetsumatsu=CONVERT(varchar,DATEPART(yyyy,@varGetsumatsu)) + '/' + 
				 		RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varGetsumatsu)),2) + '/' +
				 		RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varGetsumatsu)),2)

		/* 算出した締日が月末日の場合 */
		IF @varShimebi=@varGetsumatsu
			BEGIN
			/* ダミーのデータを「99」にセット */
			SET @varDummyKaikake=NULL
			SET @varDummyKaikake=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/99' 
			END

		ELSE	/* それ以外の場合 */
			BEGIN
			SET @varDummyKaikake=NULL
			SET @varDummyKaikake=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' +
							RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
			END
		
		
		/*------------------------------------------------------------------------*/
		/* ★★残高金額存在チェック用フラグが「1」以外の場合(前回残高金額のデータが「0」の場合)★★ */
		/* 			→S_買掛締Fを読んで必要なデータを取得 					*/
		/* [残高金額存在チェック用フラグが「1」の場合はS_買掛締Fを読まないので次のIF文を通らない] 	*/
		/*------------------------------------------------------------------------*/
		IF @intFlg<>1		/* 残高金額存在チェック用フラグが「1」以外の場合 */
			
			BEGIN		--残高金額存在チェック用フラグが「1」以外の場合のBEGIN

			/*--------------------------------------------------------*/
			/* S_買掛締Fのデータを取得			 			            */
			/*	(買掛締年月日がダミーの買掛締年月日と等しい場合のデータを取得)  */
			/*--------------------------------------------------------*/
			SET @varKaikakeshime=NULL
			SET @numZenzandaka=0
			
			SELECT
				@varKaikakeshime=S_買掛締F.買掛締年月日,
				@numZenzandaka=S_買掛締F.前月買掛残高
			FROM	
				S_買掛締F	
			WHERE
				企業CD=@KigyoCd
			AND 	仕入先CD=@numShiiresakiCd
			AND	買掛締年月日=@varDummyKaikake


			/* NULLチェック */
			IF @numZenzandaka IS NULL
				BEGIN
				SET @numZenzandaka=0
				END 
		

			/*--------------------------------------------------------------*/
			/* 	★★前月買掛残高が存在しない場合（締日に締情報がない場合）★★ 	  */
			/* 			→再度S_買掛締Fを読んで必要なデータを取得 		  */
			/* [前月買掛残高が存在する場合(締日に締情報がある場合)は次のIF文を通らない]  */
			/*--------------------------------------------------------------*/
			IF @numZenzandaka=0

				BEGIN		--前月買掛残高が存在しない場合のBEGIN
				
				/*-----------------------------------------------------*/
				/* S_買掛締Fのデータを取得						       */
				/*	(買掛締年月日が締日に直近のデータを取得,但し締日を含まない) */
				/*-----------------------------------------------------*/
				SET @varKaikakeshime=NULL
				SET @numTouzandaka=0
				
				SELECT
					@varKaikakeshime=S_買掛締F.買掛締年月日,
					@numTouzandaka=S_買掛締F.当月買掛残高
				FROM	
					S_買掛締F,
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
							S_買掛締F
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
				
				
				/*--------------------------------------------------*/
				/* 	☆☆S_買掛締Fより必要なデータを取得した場合☆☆		 */
				/*--------------------------------------------------*/
				IF @varKaikakeshime IS NOT NULL	

					BEGIN		--S_買掛締Fより必要なデータを取得した場合のBEGIN

					/*--------------------------------*/
					/* 買掛締年月日のデータを日付に変換する  */
					/*--------------------------------*/
					/* 取得した買掛締年月日が月末日の場合 */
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
					

					/*----------------------------------------------------*/
					/* S_仕入伝票HFのデータを集計  				  	     */		
					/*	(MAX買掛締年月日の次の日～前月の締日までの金額を集計)  */
					/*----------------------------------------------------*/
					SET @numShiire=0
					SET @numSyouhizei=0
						
					SELECT 
						@numShiire=SUM(CASE 伝票区分 WHEN 1 THEN -伝票合計金額 ELSE 伝票合計金額 END),
						@numSyouhizei=SUM(CASE 伝票区分 WHEN 1 THEN -伝票外税消費税金額 ELSE 伝票外税消費税金額 END) 
					FROM 
						S_仕入伝票HF 
					WHERE 
						企業CD=@KigyoCd
					AND 	仕入先CD=@numShiiresakiCd
					AND 	支払区分=0		/* 0:買掛 */
					AND	精算仕入日>CONVERT(varchar,DATEPART(yyyy,@varKaikakeshime)) + '/' + 
									RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varKaikakeshime)),2) + '/' + 
									RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varKaikakeshime)),2)
					and  	精算仕入日<CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' + 
									RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' + 
									RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)
					GROUP BY 
						企業CD, 仕入先CD
					
	
					/*----------------------------------------------------*/
					/* K_支払伝票HFのデータを集計  				  	     */
					/*	(MAX買掛締年月日の次の日～前月の締日までの金額を集計)  */
					/*----------------------------------------------------*/
					SET @numShiharai=0
			
					SELECT 
						@numShiharai=SUM(伝票合計金額)
					FROM 
						K_支払伝票HF 
					WHERE 
						企業CD=@KigyoCd
					AND 	仕入先CD=@numShiiresakiCd
					AND	支払日>CONVERT(varchar,DATEPART(yyyy,@varKaikakeshime)) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varKaikakeshime)),2) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varKaikakeshime)),2)
					and	支払日<CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)
					GROUP BY 
						企業CD, 仕入先CD
					
					
					/* NULLチェック */
					IF @numTouzandaka IS NULL
						BEGIN
						SET @numTouzandaka=0
						END
					IF @numShiire IS NULL
						BEGIN
						SET @numShiire=0
						END
					IF @numSyouhizei IS NULL
						BEGIN
						SET @numSyouhizei=0
						END
					IF @numShiharai IS NULL
						BEGIN
						SET @numShiharai=0
						END


					/* 前回残高金額を算出する */
					SET @numZenzandaka=@numTouzandaka+@numShiire+@numSyouhizei-@numShiharai
						

					END		--S_買掛締Fより必要なデータを取得した場合のEND
				
				/*--------------------------------------------------*/
				/* 	☆☆S_買掛締Fに必要なデータが存在しない場合☆☆	 */
				/*--------------------------------------------------*/
				ELSE		

					BEGIN		--S_買掛締Fにデータが存在しない場合のBEGIN

					/*-----------------------------------------------*/
					/* S_仕入伝票HFのデータを集計(前月の締日までの金額を集計) */		
					/*-----------------------------------------------*/
					SET @numShiire=0
					SET @numSyouhizei=0
						
					SELECT 
						@numShiire=SUM(CASE 伝票区分 WHEN 1 THEN -伝票合計金額 ELSE 伝票合計金額 END),
						@numSyouhizei=SUM(CASE 伝票区分 WHEN 1 THEN -伝票外税消費税金額 ELSE 伝票外税消費税金額 END) 
					FROM 
						S_仕入伝票HF 
					WHERE 
						企業CD=@KigyoCd
					AND 	仕入先CD=@numShiiresakiCd
					AND 	支払区分=0		/* 0:買掛 */
					AND  	精算仕入日<CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' + 
									RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' + 
									RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)
					GROUP BY 
						企業CD, 仕入先CD
					
	
					/*-----------------------------------------------*/
					/* K_支払伝票HFのデータを集計(前月の締日までの金額を集計) */
					/*-----------------------------------------------*/
					SET @numShiharai=0
			
					SELECT 
						@numShiharai=SUM(伝票合計金額)
					FROM 
						K_支払伝票HF 
					WHERE 
						企業CD=@KigyoCd
					AND 	仕入先CD=@numShiiresakiCd
					AND	支払日<CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' + 
								RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)
					GROUP BY 
						企業CD, 仕入先CD
					
					
					/* NULLチェック */
					IF @numShiire IS NULL
						BEGIN
						SET @numShiire=0
						END
					IF @numSyouhizei IS NULL
						BEGIN
						SET @numSyouhizei=0
						END
					IF @numShiharai IS NULL
						BEGIN
						SET @numShiharai=0
						END


					/* 前回残高金額を算出する */
					SET @numZenzandaka=@numShiire+@numSyouhizei-@numShiharai


					END		--S_買掛締Fにデータが存在しない場合のEND
				
				END		--前月買掛残高が存在しない場合のEND

			END		--残高金額存在チェック用フラグが「1」以外の場合のEND

			
		/*-------------------------------------------------*/
		/* 仕入期間内のS_仕入伝票HFのデータを集計  		         */		
		/*	(算出した仕入期間From～算出した締日までの金額を集計) */
		/*-------------------------------------------------*/
		SET @numShiire=0
		SET @numSyouhizei=0
			
		SELECT 
			@numShiire=SUM(CASE 伝票区分 WHEN 1 THEN -伝票合計金額 ELSE 伝票合計金額 END),
			@numSyouhizei=SUM(CASE 伝票区分 WHEN 1 THEN -伝票外税消費税金額 ELSE 伝票外税消費税金額 END) 
		FROM 
			S_仕入伝票HF 
		WHERE 
			企業CD=@KigyoCd
		AND 	仕入先CD=@numShiiresakiCd
		AND 	支払区分=0		/* 0:買掛 */
		AND	精算仕入日>=CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' + 
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' + 
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)
		and  	精算仕入日<=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' + 
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' + 
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
		GROUP BY 
			企業CD, 仕入先CD
		

		/*-------------------------------------------------*/
		/* 仕入期間内のK_支払伝票HFのデータを集計  	  	         */
		/*	(算出した仕入期間From～算出した締日までの金額を集計) */
		/*-------------------------------------------------*/
		SET @numShiharai=0

		SELECT 
			@numShiharai=SUM(伝票合計金額)
		FROM 
			K_支払伝票HF 
		WHERE 
			企業CD=@KigyoCd
		AND 	仕入先CD=@numShiiresakiCd
		AND	支払日>=CONVERT(varchar,DATEPART(yyyy,@varShiireFrom)) + '/' + 
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiireFrom)),2) + '/' + 
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiireFrom)),2)
		and	支払日<=CONVERT(varchar,DATEPART(yyyy,@varShimebi)) + '/' + 
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShimebi)),2) + '/' + 
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShimebi)),2)
		GROUP BY 
			企業CD, 仕入先CD

		
		/* NULLチェック */
		IF @numShiire IS NULL
			BEGIN
			SET @numShiire=0
			END
		IF @numSyouhizei IS NULL
			BEGIN
			SET @numSyouhizei=0
			END
		IF @numShiharai IS NULL
			BEGIN
			SET @numShiharai=0
			END

		/* 残高金額を算出する */
		SET @numZandaka=0
		SET @numZandaka=@numZenzandaka+@numShiire+@numSyouhizei-@numShiharai

/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----BEGIN */
		IF @HyoujiCd=2
			IF @varJishashiiresCd IS NULL
				SET @varShiharaisakiCd=CONVERT(varchar(8), @numShiiresakiCd)
			ELSE
				IF @varJishashiiresCd = ''
					SET @varShiharaisakiCd=CONVERT(varchar(8), @numShiiresakiCd)
				ELSE
					SET @varShiharaisakiCd=@varJishashiiresCd
		ELSE
			SET @varShiharaisakiCd=CONVERT(varchar(8), @numShiiresakiCd)
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----END */

		/*-------------------------*/
		/* WK_支払予定照会にデータ追加 */	
		/*-------------------------*/
		/* エラーコードをセット */
		SET @intError=99

		INSERT INTO 
			WK_支払予定照会  ( 
		   	企業CD,
			SESSIONID,
			作成日時,
			支払予定日,
			支払先CD, 
		      	支払先名,
			締日,
			支払方法,
			仕入期間,
			前期残高,
			仕入金額,
			消費税金額,
			支払金額,
/* 2006/06/19 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* 			残高金額 ) */
			残高金額,
			仕入先CD )
/* 2006/06/19 Ver 6.6.20 by T.Yoshimura----END */
		SELECT 
			@KigyoCd,
			@SessionID,		
			@SystemDate,
			@varShiharaiyotei,
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* 			@numShiiresakiCd, */
			@varShiharaisakiCd,
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----END */
			@varShiiresakiNm,
			@varShimebi,
			CASE M_企業仕入先.支払方法
				WHEN 0 THEN '振込'
				WHEN 1 THEN '現金'
				WHEN 2 THEN '小切手'
				WHEN 3 THEN '手形'
				WHEN 4 THEN '相殺'
			END,
			@varShiireFrom,
			@numZenzandaka,
			@numShiire,
			@numSyouhizei,
			@numShiharai,
/* 2006/06/19 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* 			@numZandaka */
			@numZandaka,
			@numShiiresakiCd
/* 2006/06/19 Ver 6.6.20 by T.Yoshimura----END */
		FROM
			M_企業仕入先
		WHERE
			M_企業仕入先.企業CD=@KigyoCd
		AND	M_企業仕入先.仕入先CD=@numShiiresakiCd
		

		IF @@error <> 0 GOTO ERROR_ROLLBACK


		/* 残高金額存在チェック用フラグを「1」にセット */
		SET @intFlg=1

		/* WK_支払予定照会より残高金額のデータを前回残高金額にセット */
		SET @numZenzandaka=@numZandaka


	END		--算出した支払予定日>=支払予定日FROMの場合のEND


	/*-------------------------------------*/
	/* ☆★ループカウンタのデータを１ヵ月加算する★☆ */
	/*-------------------------------------*/
	/*----------------------*/
	/* 支払予定日のデータをセット */
	/*----------------------*/
	SET @varShiharaiyotei=CONVERT(varchar,DATEPART(yyyy,@varShiharaiyotei)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiharaiyotei)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiharaiyotei)),2)

	/* 月末日を算出 */
	SET @varGetsumatsu=NULL
	SET @varGetsumatsu=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@varShiharaiyotei)) + '/' +
					CONVERT(varchar,DATEPART(mm,@varShiharaiyotei)) + '/01'))
	SET @varGetsumatsu=CONVERT(varchar,DATEPART(yyyy,@varGetsumatsu)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varGetsumatsu)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varGetsumatsu)),2)

	/* 1ヵ月後の支払予定日を求める */
	IF @varShiharaiyotei=@varGetsumatsu	/* 月末日の場合 */
		BEGIN
		SET @varShiharaiyotei=DATEADD(d,-1,DATEADD(m,2,CONVERT(varchar,DATEPART(yyyy,@varGetsumatsu)) + '/' +
						CONVERT(varchar,DATEPART(mm,@varGetsumatsu)) + '/01'))
		SET @varShiharaiyotei=CONVERT(varchar,DATEPART(yyyy,@varShiharaiyotei)) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiharaiyotei)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiharaiyotei)),2)
		END
	ELSE	/* それ以外の場合 */
		BEGIN
		SET @varShiharaiyotei=DATEADD(m,1,@varShiharaiyotei)
		SET @varShiharaiyotei=CONVERT(varchar,DATEPART(yyyy,@varShiharaiyotei)) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varShiharaiyotei)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varShiharaiyotei)),2)
		END

	
	/*------------------------*/
	/* 加算処理日付のデータをセット */
	/*------------------------*/
	SET @varDay=CONVERT(varchar,DATEPART(yyyy,@varDay)) + '/' +
				RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varDay)),2) + '/' +
				RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varDay)),2)
	
	/* 月末日を算出 */
	SET @varGetsumatsu=NULL
	SET @varGetsumatsu=DATEADD(d,-1,DATEADD(m,1,CONVERT(varchar,DATEPART(yyyy,@varDay)) + '/' +
					CONVERT(varchar,DATEPART(mm,@varDay)) + '/01'))
	SET @varGetsumatsu=CONVERT(varchar,DATEPART(yyyy,@varGetsumatsu)) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varGetsumatsu)),2) + '/' +
					RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varGetsumatsu)),2)

	/* 1ヵ月後の加算処理日付を求める */
	IF @varDay=@varGetsumatsu	/* 月末日の場合 */
		BEGIN
		SET @varDay=DATEADD(d,-1,DATEADD(m,2,CONVERT(varchar,DATEPART(yyyy,@varGetsumatsu)) + '/' +
						CONVERT(varchar,DATEPART(mm,@varGetsumatsu)) + '/01'))
		SET @varDay=CONVERT(varchar,DATEPART(yyyy,@varDay)) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varDay)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varDay)),2)
		END
	ELSE	/* それ以外の場合 */
		BEGIN
		SET @varDay=DATEADD(m,1,@varDay)
		SET @varDay=CONVERT(varchar,DATEPART(yyyy,@varDay)) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varDay)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varDay)),2)
		END


	END	--ループのEND


/* 次レコードの読込み */
FETCH NEXT FROM csrShiiresakiM 
INTO		@numShiiresakiCd,
		@varShiiresakiNm,
		@numShime_Day,
		@numShiharaisite,
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----BEGIN */
/* 		@numShiharai_Day */
		@numShiharai_Day,
		@varJishashiiresCd
/* 2006/06/20 Ver 6.6.20 by T.Yoshimura----END */
	
	

END	--「WHILE @@FETCH_STATUS <> -1」のEND


/* カーソルを閉じる */
CLOSE csrShiiresakiM

/* カーソルを削除 */
DEALLOCATE csrShiiresakiM



/*-------------------------*/
/* WK_支払予定照会存在チェック  */
/*-------------------------*/
SET @numChkCd=0

SELECT
	@numChkCd=WK_支払予定照会.企業CD
FROM 
	WK_支払予定照会 
WHERE 
	WK_支払予定照会.企業CD=@KigyoCd
AND 	WK_支払予定照会.SESSIONID=@SessionID
AND	WK_支払予定照会.作成日時=@SystemDate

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

