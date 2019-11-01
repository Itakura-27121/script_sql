SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO



DROP		PROCEDURE PH_本部受注照会

GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PH_本部受注照会
//  版数	: 001
//  機能概要	: WH_本部受注照会作成
//  引数	: 
//  戻り値	:
//  備考	:
//  更新履歴	: 2001/03/15 Ver 001 by 田中
//		: 2001/04/27 Ver 002 by 田中  部門CD・部門名称を追加
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/


CREATE        PROCEDURE PH_本部受注照会
		@SessionID varchar(20),		/* SESSIONID */
		@SystemDate varchar(19),		/* システム日付 */
		@KigyoCd numeric(8,0),		/* 企業CD */
		@SelectDay numeric(1,0),		/* 日付指定 【発注日：0  納品日：1】 */
		@SelectKubun numeric(1,0),		/* 出力区分 【店舗：0  配送部門：1】 */
		@Shitei varchar(10),			/* 指定日 */
		@SelectData varchar(5000),		/* 選択地区データ */
		@DataCnt numeric(3,0)		/* データ件数 */
 
AS


SET NoCount ON


/********************/
/*            定義             */
/********************/

DECLARE @numTikuCd numeric(4,0)		/* 抽出地区CD */

DECLARE @intIdx int					/* ループカウンタ */
DECLARE @intStart int				/* 開始文字位置 */

DECLARE @Shitei_Day varchar(10)			/* 指定日(データセット用) */

DECLARE @varNouhonbi varchar(10)		/* 納品日(カーソル用) */
DECLARE @varLastNouhin_Day varchar(10)		/* １週間前の納品日(データセット用) */

DECLARE @numChkCd numeric(8,0)		/* ファイル存在チェック用CD */

DECLARE @intError int				/* エラーコード */


/********************/
/*            処理             */
/********************/


/* トランザクション */
BEGIN TRANSACTION

	
	/*--------------------------------------*/
	/* ループカウンタ・開始文字位置にデータをセットする  */
	/*--------------------------------------*/
	SET @intIdx = 1
	SET @intStart = 1
	

	/*--------------------------------*/
	/* ループカウンタ <= データ件数の間繰り返す */
	/*--------------------------------*/
	WHILE @intIdx <= @DataCnt
	BEGIN

		/* 地区CDを抽出する */
		SET @numTikuCd=NULL
		SET @numTikuCd=CONVERT(int,SUBSTRING(@SelectData,@intStart,4))	
		
		/* 指定日のデータをセット */
		SET @Shitei_Day=CONVERT(varchar,DATEPART(yyyy,@Shitei)) + '/' +
					 	RIGHT('00' + CONVERT(varchar,DATEPART(mm,@Shitei)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@Shitei)),2)
		

		/*----------------------------------------------------------------------*/
		/* ☆☆H_発注F・M_店舗・M_店舗_配送・M_部門・VM_企業店舗食材・M_単位存在チェック☆☆ */
		/*----------------------------------------------------------------------*/
		SET @numChkCd=0

		SELECT
			@numChkCd=H_発注F.企業CD
		FROM
			H_発注F 
			INNER JOIN M_店舗 
				ON H_発注F.企業CD = M_店舗.企業CD AND H_発注F.店舗CD = M_店舗.店舗CD
			INNER JOIN M_店舗 M_店舗_配送 
				ON H_発注F.企業CD = M_店舗_配送.企業CD AND H_発注F.本部配送部門CD = M_店舗_配送.店舗CD
			LEFT JOIN M_部門
				ON H_発注F.企業CD = M_部門.企業CD AND H_発注F.店舗CD = M_部門.店舗CD
				AND H_発注F.部門CD = M_部門.部門CD
			INNER JOIN VM_企業店舗食材 
				ON H_発注F.企業CD = VM_企業店舗食材.企業CD AND H_発注F.店舗CD = VM_企業店舗食材.店舗CD 
				AND H_発注F.企業食材CD = VM_企業店舗食材.企業食材CD
			INNER JOIN M_単位 
				ON VM_企業店舗食材.本部発注単位 = M_単位.単位CD
		WHERE 
		          H_発注F.企業CD = @KigyoCd
		AND 	H_発注F.本部配送部門CD <> 0
		AND	M_店舗.地区CD = @numTikuCd
		AND	(CASE @SelectDay WHEN 0 THEN H_発注F.発注日 ELSE H_発注F.納品日 END) = @Shitei_Day

		
		/*-------------------------------------------------------------------*/
		/* 				★★WH_本部受注照会にデータ追加★★ 			*/
		/* →データが存在しない場合は次のIF文を通らず、ループカウンタ・開始文字位置を加算する */
		/*-------------------------------------------------------------------*/
		IF @numChkCd<>0

			BEGIN

			/* エラーコードをセット */
			SET @intError=99
	
			INSERT INTO
				WH_本部受注照会 (
				WH_本部受注照会.SESSIONID,
				WH_本部受注照会.作成日時,
				WH_本部受注照会.企業CD,
				WH_本部受注照会.発注日,
				WH_本部受注照会.店舗CD,
				WH_本部受注照会.店舗名,
				WH_本部受注照会.部門CD,
				WH_本部受注照会.部門名称,
				WH_本部受注照会.配送部門CD,
				WH_本部受注照会.配送部門名,
				WH_本部受注照会.納品日,
				WH_本部受注照会.食材CD,
				WH_本部受注照会.食材名,
				WH_本部受注照会.規格,
				WH_本部受注照会.入数,
				WH_本部受注照会.数量,
				WH_本部受注照会.単位 )
			SELECT	
				@SessionID, 
				@SystemDate,
				@KigyoCd, 
				CASE @SelectDay WHEN 0 THEN @Shitei_Day ELSE H_発注F.発注日 END,
				H_発注F.店舗CD,
				M_店舗.店舗名称,
				H_発注F.部門CD,
				M_部門.部門名称,
				H_発注F.本部配送部門CD, 
				M_店舗_配送.店舗名称,
		                	CASE @SelectDay WHEN 0 THEN H_発注F.納品日 ELSE @Shitei_Day END,
				VM_企業店舗食材.企業食材CD, 
				VM_企業店舗食材.企業食材名称,
				CASE
					WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				     	          REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.規格
					WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
				  		REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= REPLACE(H_発注F.納品日,'/','') THEN VM_企業店舗食材.新規格
				END,
				VM_企業店舗食材.本部入数,
				H_発注F.発注数量,
				M_単位.単位名称
			FROM
				H_発注F 
				INNER JOIN M_店舗 
					ON H_発注F.企業CD = M_店舗.企業CD AND H_発注F.店舗CD = M_店舗.店舗CD
				INNER JOIN M_店舗 M_店舗_配送 
					ON H_発注F.企業CD = M_店舗_配送.企業CD AND H_発注F.本部配送部門CD = M_店舗_配送.店舗CD
				LEFT JOIN M_部門
					ON H_発注F.企業CD = M_部門.企業CD AND H_発注F.店舗CD = M_部門.店舗CD
					AND H_発注F.部門CD = M_部門.部門CD
				INNER JOIN VM_企業店舗食材 
					ON H_発注F.企業CD = VM_企業店舗食材.企業CD AND H_発注F.店舗CD = VM_企業店舗食材.店舗CD 
					AND H_発注F.企業食材CD = VM_企業店舗食材.企業食材CD
				INNER JOIN M_単位 
					ON VM_企業店舗食材.本部発注単位 = M_単位.単位CD
			WHERE 
			          H_発注F.企業CD = @KigyoCd
			AND 	H_発注F.本部配送部門CD <> 0
			AND	M_店舗.地区CD = @numTikuCd
			AND	(CASE @SelectDay WHEN 0 THEN H_発注F.発注日 ELSE H_発注F.納品日 END) = @Shitei_Day
			ORDER BY
				CASE @SelectKubun WHEN 0 THEN H_発注F.店舗CD ELSE H_発注F.本部配送部門CD END,
				H_発注F.部門CD,
				CASE @SelectKubun WHEN 0 THEN H_発注F.本部配送部門CD ELSE H_発注F.店舗CD END

	
			IF @@error <> 0 GOTO ERROR_ROLLBACK
		

		END


		/*-----------------------------------*/
		/* ループカウンタ・開始文字位置の数を加算する */
		/*-----------------------------------*/
		SET @intIdx = @intIdx + 1
		SET @intStart =  @intStart + 4


	END

	
	/*-------------------------*/
	/* WH_本部受注照会存在チェック  */
	/*-------------------------*/
	SET @numChkCd=0

	SELECT
		@numChkCd=WH_本部受注照会.企業CD
	FROM 
		WH_本部受注照会 
	WHERE 
		WH_本部受注照会.SESSIONID = @SessionID
	AND	WH_本部受注照会.作成日時 = @SystemDate
	AND	WH_本部受注照会.企業CD = @KigyoCd
	
	IF @numChkCd=0
		BEGIN
		SET @intError=100
		IF @intError <> 0 GOTO ERROR_ROLLBACK
		END


	/*---------------------------*/
	/* WH_本部受注照会のデータを取得  */
	/*---------------------------*/
	DECLARE csrHonbuWH CURSOR FOR
	SELECT
		WH_本部受注照会.納品日
	FROM
		WH_本部受注照会
	WHERE
		WH_本部受注照会.SESSIONID = @SessionID
	AND	WH_本部受注照会.作成日時 = @SystemDate
	AND	WH_本部受注照会.企業CD = @KigyoCd

	/* カーソルのオープン */
	OPEN 	csrHonbuWH
	
	/* レコードデータの読み込み */
	FETCH NEXT FROM csrHonbuWH 
	INTO 		@varNouhonbi
	

	/* 取得レコード数分繰り返す */
	WHILE @@FETCH_STATUS <> -1
	BEGIN

		/* １週間前の納品日のデータをセット */
		SET @varLastNouhin_Day=NULL
		SET @varLastNouhin_Day=DATEADD(d,-7,@varNouhonbi)
		SET @varLastNouhin_Day=CONVERT(varchar,DATEPART(yyyy,@varLastNouhin_Day)) + '/' +
					 	RIGHT('00' + CONVERT(varchar,DATEPART(mm,@varLastNouhin_Day)),2) + '/' +
						RIGHT('00' + CONVERT(varchar,DATEPART(dd,@varLastNouhin_Day)),2)

		
		/*---------------------------*/
		/* WH_本部受注照会のデータを更新  */
		/*---------------------------*/
		/* エラーコードをセット */
		SET @intError=99

		UPDATE 
			WH_本部受注照会 
		SET 
			WH_本部受注照会.前週実績=H_発注F.発注数量
		FROM
			H_発注F
		WHERE
			WH_本部受注照会.SESSIONID = @SessionID
		AND	WH_本部受注照会.作成日時 = @SystemDate
		AND	H_発注F.企業CD = @KigyoCd
		AND	H_発注F.納品日 = @varLastNouhin_Day
		AND	WH_本部受注照会.企業CD = H_発注F.企業CD
		AND	WH_本部受注照会.店舗CD = H_発注F.店舗CD
		AND	WH_本部受注照会.配送部門CD = H_発注F.本部配送部門CD
		AND	WH_本部受注照会.食材CD = H_発注F.企業食材CD


		IF @@error <> 0 GOTO ERROR_ROLLBACK


		/* 次レコードの読み込み */
		FETCH NEXT FROM csrHonbuWH 
		INTO 		@varNouhonbi
		
	END


	/* カーソルを閉じる */
	CLOSE csrHonbuWH
	
	/* カーソルを削除 */
	DEALLOCATE csrHonbuWH

	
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
             
