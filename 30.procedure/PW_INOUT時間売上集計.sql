if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_INOUT時間売上集計]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_INOUT時間売上集計]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE PW_INOUT時間売上集計
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output

AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:PW_INOUT時間売上集計
■	版数		:13.5.8
■	機能概要	:日別INOUT時間売上Fの集計を行う
■	引数		:@varZenkaiTime(IN)	前回集計日時
■			:@varKonkaiTime(IN)	今回集計日時
■	戻り値		:@msg(OUT)		エラーメッセージ
■	備考		:
■	更新履歴	:2013/04/14	新規作成 by 土井
■	更新履歴	:2013/05/08	売上件数集計方法変更 by 土井
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

SET NoCount ON

/*------------------*/
/*		定		義			*/
/*------------------*/
--★企業M★
DECLARE @numKigyoCd_M		numeric(8,0)			--企業CD
DECLARE @varKessanTuki		varchar(2)			--決算月
DECLARE @varKessanBi		varchar(2)			--決算日
DECLARE @numNendoFlg		numeric(1,0)			--年度ﾌﾗｸﾞ
DECLARE @numGetudoFlg		numeric(1,0)			--月度ﾌﾗｸﾞ

--★日別INOUT時間売上F★
DECLARE @numKigyoCd_U		numeric(8,0)			--企業CD
DECLARE @numTenpoCd		numeric(4,0)			--店舗CD
DECLARE @varNengetudo		varchar(7)			--年月度

DECLARE @errcd			int				--エラーコード

/*------------------*/
/*	処理       	*/
/*------------------*/


BEGIN TRANSACTION	/* トランザクション */


--◆企業Mカーソル定義◆
DECLARE csrKigyo CURSOR  FOR
	
	SELECT 
		企業CD,
		CASE 決算月+1
		WHEN 13 THEN CONVERT(varchar,'01')
		ELSE RIGHT('00' + CONVERT(varchar,決算月+1),2)
		END,
		CASE 決算日
		WHEN 99 THEN CONVERT(varchar,'00')
		ELSE RIGHT('00' + CONVERT(varchar,決算日),2)
		END,
		年度ﾌﾗｸﾞ,
		月度ﾌﾗｸﾞ
	FROM 
		M_企業



--◆カーソルのオープン◆
OPEN csrKigyo

--◆レコードデータの読み込み（企業M）◆
FETCH NEXT FROM csrKigyo
INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg


--◆取得レコード数分繰り返す（企業CD分）◆
WHILE @@FETCH_STATUS <> -1
BEGIN

	--●日別INOUT時間売上Fカーソル定義●
	DECLARE csrJikan CURSOR  FOR

		SELECT 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
			WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
			WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
			ELSE LEFT(売上日,4)
			END  +  '/' + 

			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
			WHEN SUBSTRING(売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
			WHEN SUBSTRING(売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
			END
		FROM 
			A_日別INOUT時間売上F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime

		UNION
			
		SELECT 
			企業CD,
			店舗CD,
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(旧売上日,4)
			WHEN  SUBSTRING(旧売上日,6,2)='12' and SUBSTRING(旧売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,旧売上日)))
			WHEN  SUBSTRING(旧売上日,6,2)='01' and SUBSTRING(旧売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,旧売上日)))
			ELSE LEFT(旧売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,旧売上日)),2) 
			WHEN SUBSTRING(旧売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,旧売上日))),2) 
			WHEN SUBSTRING(旧売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,旧売上日)))),2)
			END
		FROM 
			AK_履歴F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
			AND	旧売上日 >= '1950/01/01'
		UNION
			
		SELECT 
			企業CD,
			店舗CD,
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(新売上日,4)
			WHEN  SUBSTRING(新売上日,6,2)='12' and SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,新売上日)))
			WHEN  SUBSTRING(新売上日,6,2)='01' and SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,新売上日)))
			ELSE LEFT(新売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,新売上日)),2) 
			WHEN SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,新売上日))),2) 
			WHEN SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,新売上日)))),2)
			END
		FROM 
			AK_履歴F
		WHERE 
			企業CD	=   @numKigyoCd_M
			AND	更新日付 >= @varZenkaiTime
			AND	更新日付 < @varKonkaiTime
			AND	新売上日 <> '9999/99/99'

		GROUP BY 
			企業CD, 
			店舗CD, 
			CASE 
			WHEN @varKessanBi ='00' THEN LEFT(新売上日,4)
			WHEN  SUBSTRING(新売上日,6,2)='12' and SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,新売上日)))
			WHEN  SUBSTRING(新売上日,6,2)='01' and SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,新売上日)))
			ELSE LEFT(新売上日,4)
			END  +  '/' + 
			CASE 
			WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,新売上日)),2) 
			WHEN SUBSTRING(新売上日,9,2) > @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,新売上日))),2) 
			WHEN SUBSTRING(新売上日,9,2) <= @varKessanBi 
				THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,新売上日)))),2)
			END


	--●カーソルのオープン●
	OPEN csrJikan

	
	--●レコードデータの読み込み（日別INOUT時間売上F）●
	FETCH NEXT FROM csrJikan
	INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

		--●取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN

			--データ削除
			DELETE FROM 
				A_月別INOUT時間売上F
			WHERE
				企業CD	=  @numKigyoCd_U
			AND	店舗CD	=  @numTenpoCd
			AND	売上年月	=  @varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--データ追加
			INSERT INTO A_月別INOUT時間売上F ( 
				企業CD, 
				店舗CD, 
				売上年月, 
				売上年度,
				INOUT区分,
				時間, 
				分, 
				O組数, 
				O客数, 
				O金額, 
				S組数, 
				S客数, 
				S金額, 
				売上件数,
				ﾕｰｻﾞID,
				更新日付 )
			SELECT 
				A_日別INOUT時間売上F.企業CD, 
				A_日別INOUT時間売上F.店舗CD, 
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(A_日別INOUT時間売上F.売上日,4)
				WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='12' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))
				WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='01' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,A_日別INOUT時間売上F.売上日)))
				ELSE LEFT(A_日別INOUT時間売上F.売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,A_日別INOUT時間売上F.売上日)),2) 
				WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日))),2) 
				WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(A_日別INOUT時間売上F.売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,A_日別INOUT時間売上F.売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,A_日別INOUT時間売上F.売上日))))	
				
				END,
				A_日別INOUT時間売上F.INOUT区分,
				A_日別INOUT時間売上F.時間,
				A_日別INOUT時間売上F.分,
				Sum(O組数) AS O組数,
				Sum(O客数) AS O客数,
				Sum(O金額) AS O金額,
				Sum(S組数) AS S組数,
				Sum(S客数) AS S客数,
				Sum(S金額) AS S金額,
				/* Count(.企業CD) AS 売上件数,  Rev 13.5.8 */
				日別時間件数.売上件数 AS 売上件数,
				'GWF060',
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

			FROM 
				A_日別INOUT時間売上F
				/* Rev 13.5.8 add start */
				, (
				SELECT
					Count(売上日) AS 売上件数
				FROM
				(
				SELECT
					売上日
				FROM
					A_日別INOUT時間売上F
				WHERE
					A_日別INOUT時間売上F.企業CD=@numKigyoCd_U
				  AND
					A_日別INOUT時間売上F.店舗CD=@numTenpoCd
		   		  AND
					(CASE 
					WHEN @varKessanBi ='00' THEN LEFT(A_日別INOUT時間売上F.売上日,4)
					WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='12' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi 
						THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))
					WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='01' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi 
						THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,A_日別INOUT時間売上F.売上日)))
					ELSE LEFT(A_日別INOUT時間売上F.売上日,4)
					END  +  '/' + 
					CASE 
					WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,A_日別INOUT時間売上F.売上日)),2) 
					WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日))),2) 
					WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))),2)
					END) =@varNengetudo
				GROUP BY
					売上日
				) 日別時間件数
				) 日別時間件数
				/* Rev 13.5.8 add end */

			GROUP BY 
				A_日別INOUT時間売上F.企業CD, 
				A_日別INOUT時間売上F.店舗CD, 
				CASE 
				WHEN @varKessanBi ='00' THEN LEFT(A_日別INOUT時間売上F.売上日,4)
				WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='12' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))
				WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='01' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,A_日別INOUT時間売上F.売上日)))
				ELSE LEFT(A_日別INOUT時間売上F.売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,A_日別INOUT時間売上F.売上日)),2) 
				WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日))),2) 
				WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(A_日別INOUT時間売上F.売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,A_日別INOUT時間売上F.売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,A_日別INOUT時間売上F.売上日))))	
				
				END,
				A_日別INOUT時間売上F.INOUT区分,
				A_日別INOUT時間売上F.時間,
				A_日別INOUT時間売上F.分,
				日別時間件数.売上件数	/* Rev 13.5.8 add */
			HAVING 
				A_日別INOUT時間売上F.企業CD=@numKigyoCd_U 
			AND 	A_日別INOUT時間売上F.店舗CD=@numTenpoCd
			AND	(CASE 
				WHEN @varKessanBi ='00' THEN LEFT(A_日別INOUT時間売上F.売上日,4)
				WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='12' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))
				WHEN  SUBSTRING(A_日別INOUT時間売上F.売上日,6,2)='01' and SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,A_日別INOUT時間売上F.売上日)))
				ELSE LEFT(A_日別INOUT時間売上F.売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,A_日別INOUT時間売上F.売上日)),2) 
				WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日))),2) 
				WHEN SUBSTRING(A_日別INOUT時間売上F.売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,A_日別INOUT時間売上F.売上日)))),2)
				END) =@varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--●次レコードの読み込み●
			FETCH NEXT FROM csrJikan 
			INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo
			
		END

	/* ●カーソルを閉じる● */
	CLOSE csrJikan
	
	/* ●カーソルを削除● */
	DEALLOCATE csrJikan


	--◆企業CD・次レコードの読み込み◆
	FETCH NEXT FROM csrKigyo 
	INTO @numKigyoCd_M,@varKessanTuki,@varKessanBi,@numNendoFlg,@numGetudoFlg

	
END

/* ◆カーソルを閉じる◆ */
CLOSE csrKigyo

/* ◆カーソルを削除◆ */
DEALLOCATE csrKigyo


COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_Proc:

	set @msg = '「PW_INOUT時間売上集計」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd_U as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '売上年月=[' + cast(@varNengetudo as varchar) + ']'

	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

