SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

drop procedure PK_支払伝票

GO



CREATE    PROCEDURE PK_支払伝票 
	@KigyoCd int,			/*企業コード*/
	@DenpyouNo int,		/*伝票No.*/	
	@UserId varchar(8),		/*ﾕｰｻﾞｰID*/
	@Phase int,			/*更新フラグ 0:更新 1:新規*/
	@DataH varchar(28),		/*ﾍｯﾀﾞｰﾃﾞｰﾀ   ①仕入先ｺｰﾄﾞ(8)  ②支払日(10) ③伝票合計金額(10)   */ 
	@MeisaiCnt int,		/*明細行数*/
	@DataM varchar(224),       	/*明細ﾃﾞｰﾀ     ①更新判定フラグ(1) ②行番号(2) ③支払方法(1)
					                     ④支払金額(10) ⑤手形番号(8) ⑥手形満期日(10)
								各7明細分*/
	@LastKoushinbi varchar(19)	/*最終更新日付*/
AS
	/**************************************************************************/
	/* 関数名: PK_支払伝票                                                                         			*/
	/* 版数	: 001		              		                                                            */
	/* 機能概要	: K_支払伝票(HF,MF)の追加・更新    		                                        */
	/* 引数         :                                                                     				          */
	/* 戻り値	:									       		*/	
	/* 備考	:										       	*/
	/* 更新履歴　	: 2001/02/20 Ver 001 by 山本						       	*/
	/* 更新履歴　	: 2004/06/02 Ver 4.6.2 金額の桁変更 8桁⇒9桁 by 山本	   	*/
	/* 更新履歴　	: 2012/12/16 Ver 12.12.16 更新時、支払日も更新対象項目に by 酒匂	   	*/
	/**************************************************************************/

	SET NoCount ON	

	/*ヘッダーファイル用変数*/
	DECLARE @numShiiresakiCd	numeric(8,0)	/* 仕入先CD */
	DECLARE @strShiharaibi		varchar(10)	/* 支払日 */	
	DECLARE @numGoukeiKin		numeric(9,0)	/* 伝票合計金額 */

	SET @numShiiresakiCd=CONVERT(numeric,SUBSTRING(@DataH,1,8))		/* 仕入先CD */
	SET @strShiharaibi=SUBSTRING(@DataH,9,10)					/* 支払日 */
	SET @numGoukeiKin=CONVERT(numeric,SUBSTRING(@DataH,19,10))		/* 伝票合計金額 */

	/*明細ファイル用変数*/
	DECLARE @numKoushinFlg  	numeric(1,0)	/* 更新フラグ*/
	DECLARE @numGyoNo		numeric(2,0)	/* 行ナンバー */	
	DECLARE @numShiharaiMethod	numeric(1,0)	/* 支払方法 */
	DECLARE @numShiharaiKin		numeric(9,0)	/* 支払金額 */
	DECLARE @numTegataNo    	numeric(8,0)	/* 手形番号 */	
	DECLARE @strTegataMankibi	varchar(10)	/* 手形満期日 */

	/*共通変数定義*/
	DECLARE @Koushinbi		varchar(19)	/*更新日*/
	DECLARE @ErrCd			numeric(3,0)	/*エラーコード(戻り値)*/
	DECLARE @intLoopCnt		int		/*ループカウンター*/
	DECLARE @intStartNo		int		/*明細情報読み取り位置*/
	DECLARE @intCutCnt		int		/*更新時金額ゼロのため読み飛ばした件数*/
	DECLARE @intExeErrcd		int		/*実行時エラーコード*/
	DECLARE @numChkKigyoCd		int		/*企業コード格納変数(存在チェック用)*/
	DECLARE @numChkCd		numeric(13,0)	/*他ユーザーチェック用変数*/

/* M_企業存在ﾁｪｯｸ */
SET @numChkKigyoCd= NULL
SELECT 
	@numChkKigyoCd = 企業CD 
FROM 
	M_企業 
WHERE 
	企業CD = @KigyoCd 

IF @numChkKigyoCd IS NULL 
	RETURN 777

	SET @Koushinbi=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
/*ﾍｯﾀﾞｰF更新処理*/

	IF @Phase=0
		BEGIN

		/* K_支払伝票HF存在ﾁｪｯｸ */
		SET @numChkCd = NULL
		SELECT 
			@numChkCd = 企業CD 
		FROM 
			K_支払伝票HF
		WHERE 
		       企業CD = @KigyoCd
		AND 伝票番号 = @DenpyouNo
		AND 更新日付=@LastKoushinbi

		/*更新日付が持ってきた日付と異なる場合は他ユーザーが同時ログオンで先に更新したことになるのでエラーとする*/
		IF @numChkCd IS NULL 
			RETURN 900

		BEGIN TRANSACTION	/* トランザクション */
		SET @intExeErrcd=100
		UPDATE K_支払伝票HF SET 伝票合計金額 = @numGoukeiKin,
							支払日 = @strShiharaibi,
				       		ﾕｰｻﾞID=@UserId,
				       		更新日付=@Koushinbi
				       	    WHERE 企業CD=@KigyoCd
				       		AND 伝票番号=@DenpyouNo
					   	/* AND 仕入先CD=@numShiiresakiCd*/
						/* AND 支払日=@strShiharaibi*/
						
		IF @@error<>0
			GOTO ErrHandler	
		END
		
	ELSE	
		BEGIN

		/* K_支払伝票HF存在ﾁｪｯｸ */
		SET @numChkCd = NULL
		SELECT 
			@numChkCd = 企業CD 
		FROM 
			K_支払伝票HF
		WHERE 
			企業CD = @KigyoCd
		AND 伝票番号 = @DenpyouNo

		IF NOT @numChkCd IS NULL 
			RETURN 950
		
		BEGIN TRANSACTION	/* トランザクション */
		SET @intExeErrcd=150

		INSERT INTO K_支払伝票HF (企業CD, 
						伝票番号,
						仕入先CD,
						支払日,
						伝票合計金額,
						ﾕｰｻﾞID,
						更新日付)
						VALUES(
						@KigyoCd,
						@DenpyouNo,
						@numShiiresakiCd,
						@strShiharaibi,
						@numGoukeiKin,
						@UserId,
						@Koushinbi)
		IF @@error<>0
			GOTO ErrHandler	
		END

/*明細F追加・更新処理*/

	/*カウンター初期値*/
	SET @intLoopCnt=0	
	SET @intCutCnt=0
	
	WHILE @intLoopCnt<=@MeisaiCnt
	
		BEGIN

			/*読み取り開始位置設定*/
			SET @intStartNo=32 * @intLoopCnt + 1
			/*変数セット*/
			SET @numKoushinFlg=CONVERT(numeric,SUBSTRING(@DataM,@intStartNo,1))		/* 更新フラグ */
			SET @numGyoNo=CONVERT(numeric,SUBSTRING(@DataM,@intStartNo+1,2))			/* 行ナンバー */
			SET @numShiharaiMethod=CONVERT(numeric,SUBSTRING(@DataM,@intStartNo+3,1))	/* 支払方法 */
			SET @numShiharaiKin=CONVERT(numeric,SUBSTRING(@DataM,@intStartNo+4,10))		/* 支払金額 */
			SET @numTegataNo=CONVERT(numeric,SUBSTRING(@DataM,@intStartNo+14,8))		/* 手形番号 */
			SET @strTegataMankibi=SUBSTRING(@DataM,@intStartNo+22,10)				/* 手形満期日*/
		
			/*更新処理*/

			IF @numKoushinFlg=0 
				BEGIN
				SET @intExeErrcd=200
					UPDATE K_支払伝票MF SET
								支払方法=@numShiharaiMethod,
								支払金額=@numShiharaiKin,
								手形番号=(CASE @numTegataNo WHEN 0 THEN null ELSE @numTegataNo END),
								手形満期日=(CASE @strTegataMankibi WHEN '0000000000' THEN '' ELSE @strTegataMankibi END),
								ﾕｰｻﾞID=@UserId,
								更新日付=@Koushinbi
					WHERE
						企業CD=@KigyoCd
					AND
						伝票番号=@DenpyouNo
					AND
						行番号=@numGyoNo

				IF @@error<>0
				GOTO ErrHandler
				END
			ELSE
				BEGIN
				SET @intExeErrcd=250
				/*追加処理*/
				/*金額が0のものは追加しない*/
					IF @numShiharaiKin=0
						SET @intCutCnt=@intCutCnt+1
					ELSE
						BEGIN		
							INSERT INTO K_支払伝票MF (
										企業CD,
										伝票番号,
										行番号,
										支払方法,
										支払金額,
										手形番号,
										手形満期日,
										ﾕｰｻﾞID,
										更新日付)
									VALUES(
										@KigyoCd,
										@DenpyouNo,
										@numGyoNo-@intCutCnt,
										@numShiharaiMethod,
										@numShiharaiKin,
										(CASE @numTegataNo WHEN 0 THEN null ELSE @numTegataNo END),
										(CASE @strTegataMankibi WHEN '0000000000' THEN '' ELSE @strTegataMankibi END),
										@UserId,
										@Koushinbi)
							IF @@error<>0
							GOTO ErrHandler
						END
				END
			SET @intLoopCnt=@intLoopCnt+1	/* ﾙｰﾌﾟｶｳﾝﾄ */
		END
	
	COMMIT TRANSACTION		/* コミット */
	RETURN 0				/*成功*/

ErrHandler:
	ROLLBACK TRANSACTION
	RETURN @intExeErrcd


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
