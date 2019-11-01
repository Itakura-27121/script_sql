SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PF_経費実績入力取得
GO

CREATE  PROCEDURE PF_経費実績入力取得
	@KigyouCd numeric(8,0),			--企業CD
	@TenpoCd numeric(4,0),			--店舗CD
	@TaisyoDate varchar(10),			--対象日
	@KamokuCd numeric(4,0)			--科目ｺｰﾄﾞ
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名	: PF_経費実績入力取得
//  版数	: 001
//  機能概要	: M_科目・M_補助科目・F_経費実績Fよりデータを取得
//  引数	: @KigyouCd 		企業CD
//  　　　	: @TenpoCd		店舗CD
//  　　　	: @TaisyoDate		対象日
//  　　　	: @KamokuCd		科目ｺｰﾄﾞ
//  戻り値	:
//  備考	:
//  更新履歴	: 2002/04/05 	Rev 1.0.0 by 林田
//	更新履歴	: 2006/02/10	Rev 6.2.10 経費科目のみを検索するようにクエリを修正 by 安倍
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       	     */
/*------------------*/

DECLARE @Counter int
DECLARE @intKamokuCD_cur int
DECLARE @intSyukeiKBN_cur int
DECLARE @strKamokuNM_cur varchar(50)
DECLARE @JissekiGokei numeric(12,0)

/*------------------*/
/*       処理      	     */
/*------------------*/

--カウンタクリア
SET @Counter =0

--科目順番テーブルを作成
CREATE TABLE #科目順番(
	集計科目CD 		numeric(4,0),
	集計科目名称 	varchar(50),
	科目CD 		numeric(4,0),
	科目名称 		varchar(50),
	補助科目CD 		numeric(4,0),
	補助科目名称 	varchar(50),
	実績金額 		numeric(9,0),
	実績金額合計		numeric(12,0),
	集計科目行番号 	numeric(3,0),
	科目行番号		numeric(3,0)

)


DECLARE main_cursor CURSOR FOR

--SELECT文
	SELECT 
	科目CD, 
	集計区分, 
	科目名称
	FROM M_科目
	WHERE 
	企業CD=@KigyouCd AND
	集計科目CD=0 AND
	経費区分=1
	ORDER BY 行番号,科目CD



OPEN main_cursor

FETCH NEXT FROM main_cursor

INTO  
@intKamokuCD_cur,
@intSyukeiKBN_cur,
@strKamokuNM_cur

-- カーソルステータスが0になるまで
WHILE @@FETCH_STATUS=0

BEGIN

	--集計科目のとき、集計科目に属している科目を取得する
	IF @intSyukeiKBN_cur=1

		BEGIN

			INSERT INTO #科目順番

			SELECT 
			@intKamokuCD_cur,
			@strKamokuNM_cur,
			M_科目.科目CD,
			M_科目.科目名称,
			ISNULL(M_補助科目.補助科目CD,0),
			M_補助科目.補助科目名称,0,0,
			@Counter,
			行番号
			FROM M_科目 LEFT JOIN M_補助科目 ON
			M_科目.企業CD=M_補助科目.企業CD AND
			M_科目.科目CD=M_補助科目.科目CD
			WHERE M_科目.企業CD=@KigyouCd AND 
			集計科目CD=@intKamokuCD_cur AND 
			経費区分=1
			ORDER BY 行番号,M_科目.科目CD

		END

	ELSE

		BEGIN

			INSERT INTO #科目順番

			SELECT 
			0,
			NULL,
			@intKamokuCD_cur,
			@strKamokuNM_cur,
			ISNULL(M_補助科目.補助科目CD,0),
			M_補助科目.補助科目名称,0,0,
			@Counter,
			0
			FROM M_科目 LEFT JOIN M_補助科目 ON
			M_科目.企業CD=M_補助科目.企業CD AND
			M_科目.科目CD=M_補助科目.科目CD
			WHERE M_科目.企業CD=@KigyouCd AND
			M_科目.科目CD=@intKamokuCD_cur 

		END


	--行番号カウントアップ
	SET @Counter = @Counter + 1

	FETCH NEXT FROM main_cursor

	INTO  
	@intKamokuCD_cur,
	@intSyukeiKBN_cur,
	@strKamokuNM_cur

END

--カーソルクローズ
CLOSE main_cursor

DEALLOCATE main_cursor


--経費実績UPDATE
	UPDATE #科目順番
	SET
	実績金額=ISNULL(F_経費実績F.実績金額,0)
	FROM 
	#科目順番 LEFT JOIN 
	F_経費実績F ON
	#科目順番.科目CD=F_経費実績F.科目CD AND
	#科目順番.補助科目CD=F_経費実績F.補助科目CD
	WHERE 企業CD=@KigyouCd AND 
	店舗CD=@TenpoCd AND 
	年月日=@TaisyoDate


--実績金額合計テーブルを作成
CREATE TABLE #実績金額合計(
	集計科目CD 		numeric(4,0),
	実績金額合計		numeric(12,0)
)

	INSERT INTO #実績金額合計
	SELECT 集計科目CD,SUM(実績金額)
	FROM #科目順番
	GROUP BY 集計科目CD


	UPDATE #科目順番
	SET
	実績金額合計=#実績金額合計.実績金額合計
	FROM #科目順番 LEFT JOIN #実績金額合計 ON
	#科目順番.集計科目CD=#実績金額合計.集計科目CD


--一時テーブルSELECT
--科目ｺｰﾄﾞ選択時は、選択された科目ｺｰﾄﾞを抽出する
IF @KamokuCd=0
	BEGIN
		SELECT * FROM #科目順番
		ORDER BY 集計科目行番号,科目行番号
	END
ELSE
	BEGIN
		SELECT * FROM #科目順番
		WHERE 科目CD=@KamokuCd
		ORDER BY 集計科目行番号,科目行番号
	END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

