if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_売上集計2]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_売上集計2]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE  PROCEDURE PW_売上集計2
			@varZenkaiTime varchar(19),
			@varKonkaiTime varchar(19),
			@msg varchar(8000) output
AS

/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	PW_売上集計2
■	版数		:	16.2.26
■	機能概要	:	日別売上F2の集計を行う
■	引数		:	@varZenkaiTime(IN)	前回集計日時
■			:	@varKonkaiTime(IN)	今回集計日時
■	戻り値		:	@msg(OUT)		エラーメッセージ
■	備考		:
■	更新履歴	: 	2013/03/01 	新規作成 by 土井
■	更新履歴	: 	2013/04/14 	項目追加対応 by 土井
■	更新履歴	: 	2016/02/26 	No.15_060 項目追加対応 by 福岡
■	更新履歴	: 	2018/04/24 	No.18_019  売上データダウンロード項目追加の件(s-843) by 藤本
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

--★日別売上F★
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

	--●日別売上F2カーソル定義●
	DECLARE csrUriDay CURSOR  FOR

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
			A_日別売上F2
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
	OPEN csrUriDay
	
	--●レコードデータの読み込み（日別売上F2）●
	FETCH NEXT FROM csrUriDay
	INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo

		--●取得レコード数分繰り返す●
		WHILE @@FETCH_STATUS <> -1
		BEGIN

			--データ削除
			DELETE FROM 
				A_月別売上F2
			WHERE
				企業CD		=  @numKigyoCd_U
			AND	店舗CD		=  @numTenpoCd
			AND	売上年月	=  @varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--データ追加
			INSERT INTO A_月別売上F2 ( 
				企業CD, 
				店舗CD, 
				売上年月, 
				売上年度, 
				販促対象売上, 
				立替金, 
				領収証発行金額, 
				報告除外数, 
				報告除外金額, 
				店内飲食合計内税抜,
				店内飲食合計内税込,
				店内飲食外税対象,
				店内飲食内税対象内税抜,
				店内飲食内税対象内税込,
				店内飲食非課税対象,
				ﾃｲｸｱｳﾄ合計内税抜,
				ﾃｲｸｱｳﾄ合計内税込,
				ﾃｲｸｱｳﾄ外税対象,
				ﾃｲｸｱｳﾄ内税対象内税抜,
				ﾃｲｸｱｳﾄ内税対象内税込,
				ﾃｲｸｱｳﾄ非課税対象,
				店頭売上合計内税抜,
				店頭売上合計内税込,
				店頭売上外税対象,
				店頭売上内税対象内税抜,
				店頭売上内税対象内税込,
				店頭売上非課税対象,
				店内飲食客数,
				ﾃｲｸｱｳﾄ客数,
				店内飲食のみ取引客数,
				ﾃｲｸｱｳﾄのみ取引客数,
				ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数,
				ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額,
				会計前一括取消件数,
				会計前一括取消金額,
				売上種別１セパレート前客数,
				売上種別１セパレート後客数,
				売上種別１商品売上計,
				売上種別２セパレート前客数,
				売上種別２セパレート後客数,
				売上種別２商品売上計,
				売上種別３セパレート前客数,
				売上種別３セパレート後客数,
				売上種別３商品売上計,
				売上種別４セパレート前客数,
				売上種別４セパレート後客数,
				売上種別４商品売上計,
				売上種別５セパレート前客数,
				売上種別５セパレート後客数,
				売上種別５商品売上計,
				売上種別６セパレート前客数,
				売上種別６セパレート後客数,
				売上種別６商品売上計,
				ﾕｰｻﾞID,
				更新日付 )
			SELECT 
				A_日別売上F2.企業CD, 
				A_日別売上F2.店舗CD, 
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
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,売上日))))	
				
				END,
				Sum(販促対象売上) AS 販促対象売上,
				Sum(立替金) AS 立替金,
				Sum(領収証発行金額) AS 領収証発行金額,
				Sum(報告除外数) AS 報告除外数,
				Sum(報告除外金額) AS 報告除外金額,
				Sum(店内飲食合計内税抜),
				Sum(店内飲食合計内税込),
				Sum(店内飲食外税対象),
				Sum(店内飲食内税対象内税抜),
				Sum(店内飲食内税対象内税込),
				Sum(店内飲食非課税対象),
				Sum(ﾃｲｸｱｳﾄ合計内税抜),
				Sum(ﾃｲｸｱｳﾄ合計内税込),
				Sum(ﾃｲｸｱｳﾄ外税対象),
				Sum(ﾃｲｸｱｳﾄ内税対象内税抜),
				Sum(ﾃｲｸｱｳﾄ内税対象内税込),
				Sum(ﾃｲｸｱｳﾄ非課税対象),
				Sum(店頭売上合計内税抜),
				Sum(店頭売上合計内税込),
				Sum(店頭売上外税対象),
				Sum(店頭売上内税対象内税抜),
				Sum(店頭売上内税対象内税込),
				Sum(店頭売上非課税対象),
				Sum(店内飲食客数),
				Sum(ﾃｲｸｱｳﾄ客数),
				Sum(店内飲食のみ取引客数),
				Sum(ﾃｲｸｱｳﾄのみ取引客数),
				Sum(ﾊﾝﾃﾞｨﾒﾆｭｰ取消件数),
				Sum(ﾊﾝﾃﾞｨﾒﾆｭｰ取消金額),
				Sum(会計前一括取消件数),
				Sum(会計前一括取消金額),
				Sum(売上種別１セパレート前客数),
				Sum(売上種別１セパレート後客数),
				Sum(売上種別１商品売上計),
				Sum(売上種別２セパレート前客数),
				Sum(売上種別２セパレート後客数),
				Sum(売上種別２商品売上計),
				Sum(売上種別３セパレート前客数),
				Sum(売上種別３セパレート後客数),
				Sum(売上種別３商品売上計),
				Sum(売上種別４セパレート前客数),
				Sum(売上種別４セパレート後客数),
				Sum(売上種別４商品売上計),
				Sum(売上種別５セパレート前客数),
				Sum(売上種別５セパレート後客数),
				Sum(売上種別５商品売上計),
				Sum(売上種別６セパレート前客数),
				Sum(売上種別６セパレート後客数),
				Sum(売上種別６商品売上計),
				'GWF060',
				REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

			FROM 
				A_日別売上F2
			GROUP BY 
				A_日別売上F2.企業CD, 
				A_日別売上F2.店舗CD, 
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
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END,
				CASE
				WHEN CONVERT(varchar,SUBSTRING(売上日,6,5)) > @varKessanTuki + '/' + @varKessanBi		
				
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numNendoFlg,売上日)))
					ELSE CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,-1,DATEADD(yyyy,@numNendoFlg,売上日))))	
				
				END
			HAVING 
				A_日別売上F2.企業CD=@numKigyoCd_U 
			AND 	A_日別売上F2.店舗CD=@numTenpoCd
			AND	(CASE 
				WHEN @varKessanBi ='00' THEN LEFT(売上日,4)
				WHEN  SUBSTRING(売上日,6,2)='12' and SUBSTRING(売上日,9,2) > @varKessanBi 
					THEN  CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg,売上日)))
				WHEN  SUBSTRING(売上日,6,2)='01' and SUBSTRING(売上日,9,2) <= @varKessanBi 
					THEN CONVERT(varchar,DATEPART(yyyy,DATEADD(yyyy,@numGetudoFlg-1,売上日)))
				ELSE LEFT(売上日,4)
				END  +  '/' + 
				CASE 
				WHEN @varKessanBi ='00' THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,売上日)),2) 
				WHEN SUBSTRING(売上日,9,2) > @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,@numGetudoFlg,売上日))),2) 
				WHEN SUBSTRING(売上日,9,2) <= @varKessanBi THEN RIGHT('00' + CONVERT(varchar,DATEPART(mm,DATEADD(m,-1,DATEADD(m,@numGetudoFlg,売上日)))),2)
				END) =@varNengetudo

			select @errcd = @@error
			IF @errcd <> 0 GOTO Error_Proc

			--●次レコードの読み込み●
			FETCH NEXT FROM csrUriDay 
			INTO @numKigyoCd_U,@numTenpoCd,@varNengetudo
			
		END

	/* ●カーソルを閉じる● */
	CLOSE csrUriDay
	
	/* ●カーソルを削除● */
	DEALLOCATE csrUriDay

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

	set @msg = '「PW_売上集計2」にてエラー発生'
	set @msg = @msg + 'ＳＱＬエラーコード=[' + cast(@errcd as varchar) + ']'
	set @msg = @msg + '企業CD=[' + cast(@numKigyoCd_U as varchar) + ']'
	set @msg = @msg + '店舗CD=[' + cast(@numTenpoCd as varchar) + ']'
	set @msg = @msg + '年月度=[' + cast(@varNengetudo as varchar) + ']'

	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 1

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

