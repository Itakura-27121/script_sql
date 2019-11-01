SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PF_SVF_損益計算書_12
GO

CREATE  PROCEDURE PF_SVF_損益計算書_12
	 @varSessionID		varchar(20)		--ｾｯｼｮﾝID
	,@varSysDate			varchar(19)		--作成日時
	,@KigyoCd 			int			--企業ｺｰﾄﾞ
	,@TenpoCd  			varchar(4000) 	--店舗ｺｰﾄﾞ
	,@varNen 			varchar(7)		--対象年月
	,@varDateF 			varchar(10)		--対象日付FROM
	,@varDateT 			varchar(10)		--対象日付TO
	,@NoSelect			int			--店舗選択なしﾌﾗｸﾞ
	,@FCKbn				int			--FC区分(0:通常 1:ｼﾞｰ機能 2:ｻﾞｰ機能 3:SVR機能)
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PF_SVF_損益計算書_12
//  版数		: 001
//  機能概要		: WF_損益計算書12ヶ月作成
//  引数		: @varSessionID  varchar(20)	ｾｯｼｮﾝID
//  			: @varSysDate	    varchar(19)	作成日時
//  			: @KigyoCd	    int			企業ｺｰﾄﾞ
//  			: @TenpoCd	    varchar(4000)	店舗ｺｰﾄﾞ
//  			: @varNen	    varchar(7)		対象年月
//  			: @varDateF	    varchar(10)	対象日付FROM
//  			: @varDateT	    varchar(10)	対象日付TO
//  			: @NoSelect	    int			店舗選択なしﾌﾗｸﾞ
//  戻り値		: 0:正常・-100:データなし・99:エラー
//  備考		: 
//  更新履歴　	: 2010/04/23 Rev1.0.0 by 田中
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*---------------*/
/*	定義	 	*/
/*---------------*/
DECLARE @agstrQuery		varchar(4000)		--SQL文字列

DECLARE @agstrZenDateF		varchar(10)		--前年FROM
DECLARE @agstrZenDateT		varchar(10)		--前年TO
DECLARE @agstrZenNen		varchar(7)		--前年月

DECLARE @agstrYokuNen		varchar(7)		--翌年月

DECLARE @ZaikoNengetu		varchar(7)		--在庫コントロール.締年月
DECLARE @ZaikoTanka		varchar(20)		--在庫コントロール.単価計算区分
DECLARE @intRecCnt		int			--データ存在チェック用SESSION変数
DECLARE @intIndex 			int			--インデックス

DECLARE @agstrYokuNenPLS	varchar(7)		--翌年月(12ヶ月データ抽出用)
DECLARE @agstrNenPLS		varchar(7)		--年月(12ヶ月データ抽出用)

DECLARE @agstrDateFPLS		varchar(10)		--年月日FROM(12ヶ月データ抽出用)
DECLARE @agstrDateTPLS		varchar(10)		--年月日TO(12ヶ月データ抽出用)

DECLARE @intUriageCnt_cur	int			--売上高カウント用
DECLARE @intTenpoCd_cur		int			--店舗コードカーソル用

DECLARE @Counter int
DECLARE @intKamokuCD_cur int
DECLARE @intSyukeiKBN_cur int
DECLARE @strKamokuNM_cur varchar(50)

/*------------------------------------------------------------------------*/
/* 					初期処理				                              */
/*------------------------------------------------------------------------*/

--前年月日セット
SET @agstrZenDateF=CONVERT(VARCHAR,DATEADD(YEAR,-1,@varDateF), 111)
	SET @agstrZenDateT=CONVERT(VARCHAR,DATEADD(YEAR,-1,@varDateT), 111)

--前年月セット
	SET @agstrZenNen=CONVERT(VARCHAR,DATEADD(YEAR,-1,@varNen + '/01'), 111)


--選択店舗をテーブルに格納
--CREATE TABLE #選択店舗(
--    企業CD numeric(8,0),
--    店舗CD numeric(4,0),
--    店舗名称 varchar(50)
--)

SET @intIndex = CHARINDEX(',',@TenpoCd)
WHILE @intIndex <> 0 
	BEGIN
	IF @FCKbn = 0
		BEGIN
			INSERT INTO SVF_損益計算書_12_選択店舗 
			SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			@KigyoCd,LEFT(@TenpoCd,@intIndex-1),店舗名称
			FROM M_店舗 WHERE 企業CD=@KigyoCd AND 店舗CD=LEFT(@TenpoCd,@intIndex-1)
			SET @TenpoCd = RIGHT(@TenpoCd,LEN(@TenpoCd)-@intIndex)
			SET @intIndex = CHARINDEX(',',@TenpoCd)
		END
	ELSE
		BEGIN
			INSERT INTO SVF_損益計算書_12_選択店舗 
			SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			LEFT(@TenpoCd,8),SUBSTRING(@TenpoCd,9,4),店舗名称
			FROM M_店舗 WHERE RIGHT('0000000' + CONVERT(Varchar,企業CD), 8) + RIGHT('000' + CONVERT(Varchar, 店舗CD), 4) =LEFT(@TenpoCd,@intIndex-1)
			SET @TenpoCd = RIGHT(@TenpoCd,LEN(@TenpoCd)-@intIndex)
			SET @intIndex = CHARINDEX(',',@TenpoCd)
		END
	END
--INSERT INTO SVF_損益計算書_12_選択店舗 
--	SELECT 
--	@KigyoCd,@TenpoCd,店舗名称
--	FROM M_店舗 WHERE 企業CD=@KigyoCd AND 店舗CD=@TenpoCd
	IF @FCKbn = 0
		BEGIN
			INSERT INTO SVF_損益計算書_12_選択店舗 
			SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			@KigyoCd,@TenpoCd,店舗名称
			FROM M_店舗 WHERE 企業CD=@KigyoCd AND 店舗CD=@TenpoCd
			SET @TenpoCd = RIGHT(@TenpoCd,LEN(@TenpoCd)-@intIndex)
			SET @intIndex = CHARINDEX(',',@TenpoCd)
		END
	ELSE
		BEGIN
			INSERT INTO SVF_損益計算書_12_選択店舗 
			SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			LEFT(@TenpoCd,8),SUBSTRING(@TenpoCd,9,4),店舗名称
			FROM M_店舗 WHERE RIGHT('0000000' + CONVERT(Varchar,企業CD), 8) + RIGHT('000' + CONVERT(Varchar, 店舗CD), 4) =@TenpoCd
			SET @TenpoCd = RIGHT(@TenpoCd,LEN(@TenpoCd)-@intIndex)
			SET @intIndex = CHARINDEX(',',@TenpoCd)
		END

/*------------------------------------------------------------------------*/
/* 					売上原価使用ファイル設定                             		*/
/*------------------------------------------------------------------------*/

--翌月セット
	SET @agstrYokuNen=CONVERT(VARCHAR,DATEADD(MONTH,-1,@varNen + '/01'), 111)

--在庫コントロールゲット

SELECT @ZaikoNengetu = 
	CASE WHEN 締年月 IS NULL THEN '1900/01' ELSE 締年月 END,
	@ZaikoTanka =
	CASE WHEN 単価計算区分=0 THEN '当月末最終仕入単価' ELSE '当月末月別総平均単価' END
FROM M_在庫ｺﾝﾄﾛｰﾙ WHERE 企業CD = @KigyoCd

/*------------------------------------------------------------------------*/
/* 					売上高作成				                              */
/*		処理内容:日別売上ファイル(純売上)を抽出	  					*/
/*------------------------------------------------------------------------*/

--番号をテーブルに格納
--CREATE TABLE #番号(
--    企業CD numeric(8,0),
--    店舗CD numeric(4,0),
--    店舗名称 varchar(50),
--    金額1 numeric(9,0),金額2 numeric(9,0),金額3 numeric(9,0),金額4 numeric(9,0),金額5 numeric(9,0),金額6 numeric(9,0),
--    金額7 numeric(9,0),金額8 numeric(9,0),金額9 numeric(9,0),金額10 numeric(9,0),金額11 numeric(9,0),金額12 numeric(9,0),金額13 numeric(9,0)
--)

INSERT INTO SVF_損益計算書_12_番号
	SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
	SVF_損益計算書_12_選択店舗.企業CD,SVF_損益計算書_12_選択店舗.店舗CD,SVF_損益計算書_12_選択店舗.店舗名称,ISNULL(売上日,'0'),
	CASE WHEN 売上日>=DATEADD(MONTH,-12 ,@varDateF) AND 売上日<=DATEADD(MONTH,-12,@varDateT) THEN 純売上 ELSE 0 END AS 金額1,
	CASE WHEN 売上日>=DATEADD(MONTH,-11 ,@varDateF) AND 売上日<=DATEADD(MONTH,-11,@varDateT) THEN 純売上 ELSE 0 END AS 金額2,
	CASE WHEN 売上日>=DATEADD(MONTH,-10 ,@varDateF) AND 売上日<=DATEADD(MONTH,-10,@varDateT) THEN 純売上 ELSE 0 END AS 金額3,
	CASE WHEN 売上日>=DATEADD(MONTH,-9 ,@varDateF) AND 売上日<=DATEADD(MONTH,-9,@varDateT) THEN 純売上 ELSE 0 END AS 金額4,
	CASE WHEN 売上日>=DATEADD(MONTH,-8 ,@varDateF) AND 売上日<=DATEADD(MONTH,-8,@varDateT) THEN 純売上 ELSE 0 END AS 金額5,
	CASE WHEN 売上日>=DATEADD(MONTH,-7 ,@varDateF) AND 売上日<=DATEADD(MONTH,-7,@varDateT) THEN 純売上 ELSE 0 END AS 金額6,
	CASE WHEN 売上日>=DATEADD(MONTH,-6 ,@varDateF) AND 売上日<=DATEADD(MONTH,-6,@varDateT) THEN 純売上 ELSE 0 END AS 金額7,
	CASE WHEN 売上日>=DATEADD(MONTH,-5 ,@varDateF) AND 売上日<=DATEADD(MONTH,-5,@varDateT) THEN 純売上 ELSE 0 END AS 金額8,
	CASE WHEN 売上日>=DATEADD(MONTH,-4 ,@varDateF) AND 売上日<=DATEADD(MONTH,-4,@varDateT) THEN 純売上 ELSE 0 END AS 金額9,
	CASE WHEN 売上日>=DATEADD(MONTH,-3 ,@varDateF) AND 売上日<=DATEADD(MONTH,-3,@varDateT) THEN 純売上 ELSE 0 END AS 金額10,
	CASE WHEN 売上日>=DATEADD(MONTH,-2 ,@varDateF) AND 売上日<=DATEADD(MONTH,-2,@varDateT) THEN 純売上 ELSE 0 END AS 金額11,
	CASE WHEN 売上日>=DATEADD(MONTH,-1 ,@varDateF) AND 売上日<=DATEADD(MONTH,-1,@varDateT) THEN 純売上 ELSE 0 END AS 金額12,
	CASE WHEN 売上日>=@varDateF AND 売上日<=@varDateT THEN 純売上 ELSE 0 END AS 金額13

FROM SVF_損益計算書_12_選択店舗
LEFT JOIN A_日別売上F ON
	SVF_損益計算書_12_選択店舗.企業CD=A_日別売上F.企業CD AND SVF_損益計算書_12_選択店舗.店舗CD=A_日別売上F.店舗CD
WHERE	SVF_損益計算書_12_選択店舗.SESSIONID=CONVERT(varchar,@varSessionID) AND 
		SVF_損益計算書_12_選択店舗.作成日時=CONVERT(varchar,@varSysDate) AND 
		SVF_損益計算書_12_選択店舗.企業CD=@KigyoCd

--売上高テーブルを作成
--CREATE TABLE #売上高(
--    企業CD numeric(8,0),
--    店舗CD numeric(4,0),
--    店舗名称 varchar(50),
--    金額1 numeric(9,0),金額2 numeric(9,0),金額3 numeric(9,0),金額4 numeric(9,0),金額5 numeric(9,0),
--	金額6 numeric(9,0),金額7 numeric(9,0),金額8 numeric(9,0),金額9 numeric(9,0),金額10 numeric(9,0),
--	金額11 numeric(9,0),金額12 numeric(9,0),金額13 numeric(9,0)
--)

INSERT INTO SVF_損益計算書_12_売上高
	SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
		企業CD,店舗CD,店舗名称,
		ISNULL(SUM(金額1),0),ISNULL(SUM(金額2),0),ISNULL(SUM(金額3),0),
		ISNULL(SUM(金額4),0),ISNULL(SUM(金額5),0),ISNULL(SUM(金額6),0),
		ISNULL(SUM(金額7),0),ISNULL(SUM(金額8),0),ISNULL(SUM(金額9),0),
		ISNULL(SUM(金額10),0),ISNULL(SUM(金額11),0),ISNULL(SUM(金額12),0),ISNULL(SUM(金額13),0)
	FROM SVF_損益計算書_12_番号
	WHERE	SVF_損益計算書_12_番号.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			SVF_損益計算書_12_番号.作成日時=CONVERT(varchar,@varSysDate) AND 
			SVF_損益計算書_12_番号.企業CD=@KigyoCd
	GROUP BY SESSIONID,作成日時,企業CD,店舗CD,店舗名称

/*------------------------------------------------------------------------------------*/
/* 					売上原価作成									*/
/*		処理内容:在庫コントロールファイルより締年月を判定し、在庫ファイルまたは				*/
/*				在庫履歴ファイルより(金額)を抽出 							*/
/*------------------------------------------------------------------------------------*/

--売上原価テーブルを作成
--CREATE TABLE #売上原価(
--    企業CD numeric(8,0),
--    店舗CD numeric(4,0),
--    店舗名称 varchar(50),
--    金額1 numeric(9,0),金額2 numeric(9,0),金額3 numeric(9,0),金額4 numeric(9,0),金額5 numeric(9,0),
--	金額6 numeric(9,0),金額7 numeric(9,0),金額8 numeric(9,0),金額9 numeric(9,0),金額10 numeric(9,0),
--	金額11 numeric(9,0),金額12 numeric(9,0),金額13 numeric(9,0)
--)

	INSERT INTO SVF_損益計算書_12_売上原価 (SESSIONID,作成日時,企業CD,店舗CD,店舗名称)
	SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),企業CD,店舗CD,店舗名称 FROM SVF_損益計算書_12_選択店舗
	WHERE	SVF_損益計算書_12_選択店舗.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			SVF_損益計算書_12_選択店舗.作成日時=CONVERT(varchar,@varSysDate) AND 
			SVF_損益計算書_12_選択店舗.企業CD=@KigyoCd

--金額をUPDATE(全月分)

	SET @intIndex=1
	SET @agstrNenPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12,@varNen + '/01'), 111)
	SET @agstrYokuNenPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12,@agstrYokuNen + '/01'), 111)

	WHILE @intIndex<14

		BEGIN

		SET  @agstrQuery ='

			UPDATE SVF_損益計算書_12_売上原価
			SET 
				金額' + CONVERT(VARCHAR,@intIndex) + '=ISNULL(在庫当年.原価,0)

				FROM SVF_損益計算書_12_売上原価 '

			--在庫ファイル当月分
			IF @ZaikoNengetu < @agstrNenPLS

				BEGIN

				SET @agstrQuery = @agstrQuery + 

				'LEFT JOIN
					(
					SELECT G_在庫F.企業CD,G_在庫F.店舗CD,
					SUM(
						(CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月移動出庫金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月移動出庫金額
							ELSE 0
						END+
						CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月売上出庫金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月売上出庫金額
							ELSE 0
						END+
						CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月入力出庫金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月入力出庫金額
							ELSE 0
						END+
						CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月ﾒﾆｭｰ廃棄金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月ﾒﾆｭｰ廃棄金額
							ELSE 0
						END+
						CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月食材廃棄金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月食材廃棄金額
							ELSE 0
						END+
						CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月棚卸出庫金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月棚卸出庫金額
							ELSE 0
						END)-
						(CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月本部移動入庫金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月本部移動入庫金額
							ELSE 0
						END+
						CASE
							WHEN 年月=' + '''' + @agstrNenPLS + '''' + ' THEN 当月移動入庫金額
							WHEN 年月=' + '''' + @agstrYokuNenPLS + '''' + ' THEN 翌月移動入庫金額
							ELSE 0
						END)
					) AS 原価
					FROM ((G_在庫F 
					LEFT JOIN M_企業食材 ON 
					(G_在庫F.企業食材CD = M_企業食材.企業食材CD) AND (G_在庫F.企業CD = M_企業食材.企業CD)) 
					LEFT JOIN M_大分類 ON 
					(M_企業食材.企業CD = M_大分類.企業CD) AND (M_企業食材.大分類CD = M_大分類.大分類CD)) 
					LEFT JOIN M_科目 ON 
					(M_大分類.科目CD = M_科目.科目CD) AND (M_大分類.企業CD = M_科目.企業CD)
					WHERE M_科目.経費区分<>1
					GROUP BY G_在庫F.企業CD,G_在庫F.店舗CD
					) 在庫当年
					ON SVF_損益計算書_12_売上原価.企業CD=在庫当年.企業CD AND SVF_損益計算書_12_売上原価.店舗CD=在庫当年.店舗CD 
					WHERE	SVF_損益計算書_12_売上原価.SESSIONID=' + '''' + CONVERT(varchar,@varSessionID) + '''' + ' AND 
							SVF_損益計算書_12_売上原価.作成日時=' + '''' + CONVERT(varchar,@varSysDate)  + '''' + ' AND 
							SVF_損益計算書_12_売上原価.企業CD=' + CONVERT(VARCHAR,@KigyoCd)

					END

			--在庫履歴ファイル
			ELSE
			
				BEGIN
		
				SET @agstrQuery = @agstrQuery + 
		
				'LEFT JOIN
					(SELECT 
						G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,
						SUM(((当月移動出庫数+当月売上出庫数+当月入力出庫数+
						当月ﾒﾆｭｰ廃棄数+当月食材廃棄数+
						当月棚卸出庫数)-(当月本部移動入庫数+
						当月移動入庫数))*' + @ZaikoTanka + ') AS 原価
					FROM ((G_在庫履歴F 
					LEFT JOIN M_企業食材 ON 
					(G_在庫履歴F.企業食材CD = M_企業食材.企業食材CD) AND (G_在庫履歴F.企業CD = M_企業食材.企業CD)) 
					LEFT JOIN M_大分類 ON 
					(M_企業食材.企業CD = M_大分類.企業CD) AND (M_企業食材.大分類CD = M_大分類.大分類CD)) 
					LEFT JOIN M_科目 ON 
					(M_大分類.科目CD = M_科目.科目CD) AND (M_大分類.企業CD = M_科目.企業CD)
					WHERE 年月=' + '''' + @agstrNenPLS + '''' + ' AND M_科目.経費区分<>1
					GROUP BY G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,年月) 在庫当年
				ON SVF_損益計算書_12_売上原価.企業CD=在庫当年.企業CD AND SVF_損益計算書_12_売上原価.店舗CD=在庫当年.店舗CD 
				WHERE	SVF_損益計算書_12_売上原価.SESSIONID=' + '''' + CONVERT(varchar,@varSessionID)  + '''' + ' AND 
						SVF_損益計算書_12_売上原価.作成日時=' + '''' + CONVERT(varchar,@varSysDate)  + '''' + ' AND 
						SVF_損益計算書_12_売上原価.企業CD=' + CONVERT(VARCHAR,@KigyoCd)

				END

		exec(@agstrQuery)

		SET @agstrNenPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12+@intIndex,@varNen + '/01'), 111)
		SET @agstrYokuNenPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12+@intIndex,@agstrYokuNen + '/01'), 111)
		SET @intIndex=@intIndex+1

		END

/*------------------------------------------------------------------------*/
/* 			行番号ごとにならべた一時テーブル「科目順番」作成	                              */
/*------------------------------------------------------------------------*/

SET @Counter =0

--科目順番テーブルを作成
--CREATE TABLE #科目順番(
--	経費CD  numeric(1,0),
--	集計科目CD numeric(4,0),
--	集計科目名称 varchar(50),
--	科目CD numeric(4,0),
--	科目名称 varchar(50),
--	集計科目行番号 numeric(3,0),
--	科目行番号 numeric(3,0)
--)

DECLARE main_cursor CURSOR FOR

--SELECT文
	SELECT 
	科目CD, 集計区分, 科目名称
	FROM M_科目
	WHERE 
	企業CD=@KigyoCd AND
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

	IF @intSyukeiKBN_cur=1

		BEGIN

			INSERT INTO SVF_損益計算書_12_科目順番 

			SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			@KigyoCd,
			0,
			@intKamokuCD_cur,
			@strKamokuNM_cur,
			科目CD,
			科目名称,
			@Counter,
			行番号
			FROM M_科目
			WHERE 企業CD=@KigyoCd AND 
			集計科目CD=@intKamokuCD_cur AND 
			経費区分=1
			ORDER BY 行番号,科目CD

			SET @Counter = @Counter + 1

		END

		INSERT INTO SVF_損益計算書_12_科目順番 (
		SESSIONID,
		作成日時,
		企業cd,
		経費CD,
		集計科目CD,
		集計科目名称,
		科目CD,
		科目名称,
		集計科目行番号,
		科目行番号)
		VALUES (
		CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
		@KigyoCd,
		1,
		@intKamokuCD_cur,
		@strKamokuNM_cur,
		0,
		NULL,
		@Counter,
		0)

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

/*------------------------------------------------------------------------*/
/* 					科目作成				                              */
/*------------------------------------------------------------------------*/

--科目テーブルを作成
--CREATE TABLE #科目(
--    企業CD numeric(8,0),
--    店舗CD numeric(4,0),
--    店舗名称 varchar(50),
--    経費CD numeric(4,0),
--    集計科目CD numeric(4,0),
--    集計科目名称 varchar(50),
--    科目CD numeric(4,0),
--    科目名称 varchar(50),
--    行番号1 numeric(2,0),
--    行番号2 numeric(2,0),
--    金額1 numeric(9,0),金額2 numeric(9,0),金額3 numeric(9,0),金額4 numeric(9,0),金額5 numeric(9,0),
--    金額6 numeric(9,0),金額7 numeric(9,0),金額8 numeric(9,0),金額9 numeric(9,0),金額10 numeric(9,0),
--    金額11 numeric(9,0),金額12 numeric(9,0),金額13 numeric(9,0)
--)

INSERT INTO SVF_損益計算書_12_科目

SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
		SVF_損益計算書_12_選択店舗.企業CD,SVF_損益計算書_12_選択店舗.店舗CD,SVF_損益計算書_12_選択店舗.店舗名称,
		SVF_損益計算書_12_科目順番.経費CD,
		SVF_損益計算書_12_科目順番.集計科目CD,SVF_損益計算書_12_科目順番.集計科目名称,
		SVF_損益計算書_12_科目順番.科目CD,SVF_損益計算書_12_科目順番.科目名称,
		SVF_損益計算書_12_科目順番.集計科目行番号,SVF_損益計算書_12_科目順番.科目行番号,
		0,0,0,0,0,0,0,0,0,0,0,0,0
		FROM SVF_損益計算書_12_選択店舗,SVF_損益計算書_12_科目順番
		WHERE	SVF_損益計算書_12_選択店舗.SESSIONID=CONVERT(varchar,@varSessionID) AND 
				SVF_損益計算書_12_選択店舗.作成日時=CONVERT(varchar,@varSysDate) AND 
				SVF_損益計算書_12_選択店舗.企業CD=@KigyoCd AND
				SVF_損益計算書_12_科目順番.SESSIONID=CONVERT(varchar,@varSessionID) AND 
				SVF_損益計算書_12_科目順番.作成日時=CONVERT(varchar,@varSysDate) AND 
				SVF_損益計算書_12_科目順番.企業CD=@KigyoCd
ORDER BY SVF_損益計算書_12_選択店舗.企業CD,SVF_損益計算書_12_選択店舗.店舗CD,
		SVF_損益計算書_12_科目順番.集計科目行番号,SVF_損益計算書_12_科目順番.科目行番号

/*------------------------------------------------------------------------*/
/* 					明細部作成			                              	*/
/*------------------------------------------------------------------------*/

	SET @intIndex=1
	SET @agstrDateFPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12,@varDateF), 111)
	SET @agstrDateTPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12,@varDateT), 111)

	WHILE @intIndex<14

		BEGIN

		SET  @agstrQuery ='

			UPDATE SVF_損益計算書_12_科目
			SET 
				金額' + CONVERT(VARCHAR,@intIndex) + '=ISNULL(科目実績.実績合計,0)

			FROM SVF_損益計算書_12_科目 

			LEFT JOIN 
				(SELECT F_経費実績F.企業CD,F_経費実績F.店舗CD,F_経費実績F.科目CD, 
				SUM(F_経費実績F.実績金額) AS 実績合計
				FROM F_経費実績F
				WHERE F_経費実績F.年月日 BETWEEN ' + '''' + @agstrDateFPLS + '''' + ' AND ' + '''' + @agstrDateTPLS + '''' + '
				GROUP BY F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD)
			科目実績 ON 
			(CASE WHEN SVF_損益計算書_12_科目.科目CD=0 THEN SVF_損益計算書_12_科目.集計科目CD ELSE SVF_損益計算書_12_科目.科目CD END=
			科目実績.科目CD) AND 
			(SVF_損益計算書_12_科目.店舗CD = 科目実績.店舗CD) AND 
			(SVF_損益計算書_12_科目.企業CD = 科目実績.企業CD)
			WHERE	SVF_損益計算書_12_科目.SESSIONID=' + '''' + CONVERT(varchar,@varSessionID) + '''' + ' AND 
					SVF_損益計算書_12_科目.作成日時=' + '''' + CONVERT(varchar,@varSysDate) + '''' + ' AND 
					SVF_損益計算書_12_科目.企業CD=' + CONVERT(VARCHAR,@KigyoCd)

			exec(@agstrQuery)

			SET @agstrDateFPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12+@intIndex,@varDateF), 111)
			SET @agstrDateTPLS=CONVERT(VARCHAR,DATEADD(MONTH,-12+@intIndex,@varDateT), 111)
			SET @intIndex=@intIndex+1

		END

/*------------------------------------------------------------------------*/
/* 					ﾜｰｸﾌｧｲﾙに追加		                              	*/
/*------------------------------------------------------------------------*/

BEGIN TRANSACTION	/* トランザクション */	

	INSERT INTO SVF_損益計算書_12
		(
		SESSIONID
		,作成日時
		,企業CD
		,店舗CD
		,店舗名称
		,合計CD
		,合計名称
		,経費CD
		,集計科目CD
		,集計科目名称
		,科目CD
		,科目名称
		,行番号1
		,行番号2
		,金額1
		,金額2
		,金額3
		,金額4
		,金額5
		,金額6
		,金額7
		,金額8
		,金額9
		,金額10
		,金額11
		,金額12
		,金額13
		,平均月額
		,平均構成比
		,構成比前年同月
		,構成比当月
		)
		(	
		SELECT
			CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			企業CD,店舗CD,店舗名称,
			1,CONVERT(varchar,'売上高'),0,0,null,0,null,0,0,
			ISNULL(金額1,0),ISNULL(金額2,0),ISNULL(金額3,0),
			ISNULL(金額4,0),ISNULL(金額5,0),ISNULL(金額6,0),
			ISNULL(金額7,0),ISNULL(金額8,0),ISNULL(金額9,0),
			ISNULL(金額10,0),ISNULL(金額11,0),ISNULL(金額12,0),ISNULL(金額13,0),0,0,0,0
		FROM SVF_損益計算書_12_売上高
		WHERE	SVF_損益計算書_12_売上高.SESSIONID=CONVERT(varchar,@varSessionID) AND 
				SVF_損益計算書_12_売上高.作成日時=CONVERT(varchar,@varSysDate) AND 
				SVF_損益計算書_12_売上高.企業CD=@KigyoCd

	UNION
		SELECT
			CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			企業CD,店舗CD,店舗名称,
			2,CONVERT(varchar,'売上原価'),0,0,null,0,null,0,0,
			ISNULL(金額1,0),ISNULL(金額2,0),ISNULL(金額3,0),
			ISNULL(金額4,0),ISNULL(金額5,0),ISNULL(金額6,0),
			ISNULL(金額7,0),ISNULL(金額8,0),ISNULL(金額9,0),
			ISNULL(金額10,0),ISNULL(金額11,0),ISNULL(金額12,0),ISNULL(金額13,0),0,0,0,0
		FROM SVF_損益計算書_12_売上原価
		WHERE	SVF_損益計算書_12_売上原価.SESSIONID=CONVERT(varchar,@varSessionID) AND 
				SVF_損益計算書_12_売上原価.作成日時=CONVERT(varchar,@varSysDate) AND 
				SVF_損益計算書_12_売上原価.企業CD=@KigyoCd
	UNION
		SELECT
			CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			企業CD,店舗CD,店舗名称,
			4,null,経費CD,集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
			ISNULL(金額1,0),ISNULL(金額2,0),ISNULL(金額3,0),
			ISNULL(金額4,0),ISNULL(金額5,0),ISNULL(金額6,0),
			ISNULL(金額7,0),ISNULL(金額8,0),ISNULL(金額9,0),
			ISNULL(金額10,0),ISNULL(金額11,0),ISNULL(金額12,0),ISNULL(金額13,0),0,0,0,0
		FROM SVF_損益計算書_12_科目
		WHERE	SVF_損益計算書_12_科目.SESSIONID=CONVERT(varchar,@varSessionID) AND 
				SVF_損益計算書_12_科目.作成日時=CONVERT(varchar,@varSysDate) AND 
				SVF_損益計算書_12_科目.企業CD=@KigyoCd
		)
		
	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					売上総利益作成			                              */
/*------------------------------------------------------------------------*/

	INSERT INTO SVF_損益計算書_12
		(
		SESSIONID
		,作成日時
		,企業CD
		,店舗CD
		,店舗名称
		,合計CD
		,合計名称
		,経費CD
		,集計科目CD
		,集計科目名称
		,科目CD
		,科目名称
		,行番号1
		,行番号2
		,金額1
		,金額2
		,金額3
		,金額4
		,金額5
		,金額6
		,金額7
		,金額8
		,金額9
		,金額10
		,金額11
		,金額12
		,金額13
		,平均月額
		,平均構成比
		,構成比前年同月
		,構成比当月
		)
		(	

	SELECT 売上高.SESSIONID,
		売上高.作成日時,
		売上高.企業CD,
		売上高.店舗CD,
		売上高.店舗名称,
		3,CONVERT(varchar,'売上総利益'),0,0,null,0,null,0,0,
		売上高.金額1-売上原価.金額1,
		売上高.金額2-売上原価.金額2,
		売上高.金額3-売上原価.金額3,
		売上高.金額4-売上原価.金額4,
		売上高.金額5-売上原価.金額5,
		売上高.金額6-売上原価.金額6,
		売上高.金額7-売上原価.金額7,
		売上高.金額8-売上原価.金額8,
		売上高.金額9-売上原価.金額9,
		売上高.金額10-売上原価.金額10,
		売上高.金額11-売上原価.金額11,
		売上高.金額12-売上原価.金額12,
		売上高.金額13-売上原価.金額13,0,0,0,0

		FROM 
		(SELECT * FROM SVF_損益計算書_12 WHERE 合計CD=1) 売上高 INNER JOIN 
		(SELECT * FROM SVF_損益計算書_12 WHERE 合計CD=2) 売上原価 ON 
		(売上高.SESSIONID = 売上原価.SESSIONID) AND
		(売上高.作成日時 = 売上原価.作成日時) AND
		(売上高.企業CD = 売上原価.企業CD) AND
		(売上高.店舗CD = 売上原価.店舗CD)
		WHERE 
		(売上高.SESSIONID=CONVERT(varchar,@varSessionID)) AND 
		(売上高.作成日時=CONVERT(varchar,@varSysDate)) AND 
		(売上高.企業CD=@KigyoCd)
		
		)
	IF @@error <> 0 GOTO Error_RollBack


/*------------------------------------------------------------------------*/
/* 					明細部作成(集計科目)					*/
/*------------------------------------------------------------------------*/

	UPDATE SVF_損益計算書_12
	SET 
		金額1=ISNULL(損益計算書集計科目.金額1,0),
		金額2=ISNULL(損益計算書集計科目.金額2,0),
		金額3=ISNULL(損益計算書集計科目.金額3,0),
		金額4=ISNULL(損益計算書集計科目.金額4,0),
		金額5=ISNULL(損益計算書集計科目.金額5,0),
		金額6=ISNULL(損益計算書集計科目.金額6,0),
		金額7=ISNULL(損益計算書集計科目.金額7,0),
		金額8=ISNULL(損益計算書集計科目.金額8,0),
		金額9=ISNULL(損益計算書集計科目.金額9,0),
		金額10=ISNULL(損益計算書集計科目.金額10,0),
		金額11=ISNULL(損益計算書集計科目.金額11,0),
		金額12=ISNULL(損益計算書集計科目.金額12,0),
		金額13=ISNULL(損益計算書集計科目.金額13,0)

	FROM SVF_損益計算書_12 
			
	INNER JOIN
		(SELECT 
			SESSIONID,作成日時,企業CD,店舗CD,集計科目CD,
			SUM(金額1) AS 金額1,
			SUM(金額2) AS 金額2,
			SUM(金額3) AS 金額3,
			SUM(金額4) AS 金額4,
			SUM(金額5) AS 金額5,
			SUM(金額6) AS 金額6,
			SUM(金額7) AS 金額7,
			SUM(金額8) AS 金額8,
			SUM(金額9) AS 金額9,
			SUM(金額10) AS 金額10,
			SUM(金額11) AS 金額11,
			SUM(金額12) AS 金額12,
			SUM(金額13) AS 金額13
		FROM SVF_損益計算書_12
		WHERE 合計CD=4 AND 経費CD=0 --AND 集計科目名称 IS NULL
		GROUP BY SESSIONID,作成日時,企業CD,店舗CD,集計科目CD)
	損益計算書集計科目 ON

	(SVF_損益計算書_12.集計科目CD = 損益計算書集計科目.集計科目CD) AND 
	(SVF_損益計算書_12.店舗CD = 損益計算書集計科目.店舗CD) AND 
	(SVF_損益計算書_12.企業CD = 損益計算書集計科目.企業CD) AND 
	(SVF_損益計算書_12.作成日時 = 損益計算書集計科目.作成日時) AND 
	(SVF_損益計算書_12.SESSIONID = 損益計算書集計科目.SESSIONID)

	WHERE	SVF_損益計算書_12.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			SVF_損益計算書_12.作成日時=CONVERT(varchar,@varSysDate) AND 
			SVF_損益計算書_12.企業CD=@KigyoCd AND 
			SVF_損益計算書_12.経費CD=1 AND SVF_損益計算書_12.科目CD=0

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					販売管理費計作成		                              	*/
/*------------------------------------------------------------------------*/

	INSERT INTO SVF_損益計算書_12
		(
		SESSIONID
		,作成日時
		,企業CD
		,店舗CD
		,店舗名称
		,合計CD
		,合計名称
		,経費CD
		,集計科目CD
		,集計科目名称
		,科目CD
		,科目名称
		,行番号1
		,行番号2
		,金額1
		,金額2
		,金額3
		,金額4
		,金額5
		,金額6
		,金額7
		,金額8
		,金額9
		,金額10
		,金額11
		,金額12
		,金額13
		,平均月額
		,平均構成比
		,構成比前年同月
		,構成比当月
		)
		(	

		SELECT
			SESSIONID,作成日時,
			企業CD,店舗CD,店舗名称,
			5,CONVERT(varchar,'販売管理費計'),0,
			0,null,0,null,0,0,
			SUM(金額1),SUM(金額2),SUM(金額3),SUM(金額4),SUM(金額5),
			SUM(金額6),SUM(金額7),SUM(金額8),SUM(金額9),SUM(金額10),
			SUM(金額11),SUM(金額12),SUM(金額13),0,0,0,0

		FROM SVF_損益計算書_12
			WHERE 合計CD=4 AND 科目CD=0 AND 
					SESSIONID=CONVERT(varchar,@varSessionID) AND 
					作成日時=CONVERT(varchar,@varSysDate) AND 
					企業CD=@KigyoCd
			GROUP BY SESSIONID,作成日時,企業CD,店舗CD,店舗名称
)
	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					営業利益作成			                             		*/
/*------------------------------------------------------------------------*/

	INSERT INTO SVF_損益計算書_12
		(
		SESSIONID
		,作成日時
		,企業CD
		,店舗CD
		,店舗名称
		,合計CD
		,合計名称
		,経費CD
		,集計科目CD
		,集計科目名称
		,科目CD
		,科目名称
		,行番号1
		,行番号2
		,金額1
		,金額2
		,金額3
		,金額4
		,金額5
		,金額6
		,金額7
		,金額8
		,金額9
		,金額10
		,金額11
		,金額12
		,金額13
		,平均月額
		,平均構成比
		,構成比前年同月
		,構成比当月
		)
		(	

		SELECT
			売上高.SESSIONID,売上高.作成日時,
			売上高.企業CD,売上高.店舗CD,売上高.店舗名称,
			6,CONVERT(varchar,'営業利益'),0,
			0,null,0,null,0,0,
			売上高.金額1-売上原価.金額1-販売管理費.金額1,
			売上高.金額2-売上原価.金額2-販売管理費.金額2,
			売上高.金額3-売上原価.金額3-販売管理費.金額3,
			売上高.金額4-売上原価.金額4-販売管理費.金額4,
			売上高.金額5-売上原価.金額5-販売管理費.金額5,
			売上高.金額6-売上原価.金額6-販売管理費.金額6,
			売上高.金額7-売上原価.金額7-販売管理費.金額7,
			売上高.金額8-売上原価.金額8-販売管理費.金額8,
			売上高.金額9-売上原価.金額9-販売管理費.金額9,
			売上高.金額10-売上原価.金額10-販売管理費.金額10,
			売上高.金額11-売上原価.金額11-販売管理費.金額11,
			売上高.金額12-売上原価.金額12-販売管理費.金額12,
			売上高.金額13-売上原価.金額13-販売管理費.金額13,
			0,0,0,0

			FROM (
					(SELECT * FROM SVF_損益計算書_12 WHERE 合計CD=1) 売上高 
					INNER JOIN 
					(SELECT * FROM SVF_損益計算書_12 WHERE 合計CD=2) 売上原価 ON 
					(売上高.店舗CD = 売上原価.店舗CD) AND 
					(売上高.企業CD = 売上原価.企業CD) AND 
					(売上高.作成日時 = 売上原価.作成日時) AND 
					(売上高.SESSIONID = 売上原価.SESSIONID)) 
				INNER JOIN 
					(SELECT * FROM SVF_損益計算書_12 WHERE 合計CD=5) 販売管理費 ON 
					(売上原価.店舗CD = 販売管理費.店舗CD) AND 
					(売上原価.企業CD = 販売管理費.企業CD) AND 
					(売上原価.作成日時 = 販売管理費.作成日時) AND 
					(売上原価.SESSIONID = 販売管理費.SESSIONID)
			WHERE
				売上高.SESSIONID=CONVERT(varchar,@varSessionID) AND 
				売上高.作成日時=CONVERT(varchar,@varSysDate) AND 
				売上高.企業CD=@KigyoCd
			)
	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					総合計作成			                             		*/
/*------------------------------------------------------------------------*/

	--選択なしのみ総合計を登録する
	IF @NoSelect = 1 AND @FCKbn <> 3
		BEGIN

			INSERT INTO SVF_損益計算書_12
		(
		SESSIONID
		,作成日時
		,企業CD
		,店舗CD
		,店舗名称
		,合計CD
		,合計名称
		,経費CD
		,集計科目CD
		,集計科目名称
		,科目CD
		,科目名称
		,行番号1
		,行番号2
		,金額1
		,金額2
		,金額3
		,金額4
		,金額5
		,金額6
		,金額7
		,金額8
		,金額9
		,金額10
		,金額11
		,金額12
		,金額13
		,平均月額
		,平均構成比
		,構成比前年同月
		,構成比当月
		)
		(	
		
				SELECT
					SESSIONID,作成日時,
					企業CD,
					99999,'総合計', 
					合計CD,合計名称,
					経費CD,
					集計科目CD,集計科目名称,
					科目CD,科目名称,
					行番号1,行番号2,
					SUM(金額1),SUM(金額2),SUM(金額3),SUM(金額4),SUM(金額5),
					SUM(金額6),SUM(金額7),SUM(金額8),SUM(金額9),SUM(金額10),
					SUM(金額11),SUM(金額12),SUM(金額13),
					0,0,0,0

					FROM SVF_損益計算書_12 

					WHERE
						SESSIONID=CONVERT(varchar,@varSessionID) AND 
						作成日時=CONVERT(varchar,@varSysDate) AND
						企業CD=@KigyoCd
					
					GROUP BY 
					SESSIONID,作成日時,企業CD,合計CD,合計名称,
					経費CD,集計科目CD,集計科目名称,
					科目CD,科目名称,行番号1,行番号2
		)

			IF @@error <> 0 GOTO Error_RollBack

		END
	IF @NoSelect = 1 AND @FCKbn = 3
		BEGIN

			INSERT INTO SVF_損益計算書_12
		(
		SESSIONID
		,作成日時
		,企業CD
		,店舗CD
		,店舗名称
		,合計CD
		,合計名称
		,経費CD
		,集計科目CD
		,集計科目名称
		,科目CD
		,科目名称
		,行番号1
		,行番号2
		,金額1
		,金額2
		,金額3
		,金額4
		,金額5
		,金額6
		,金額7
		,金額8
		,金額9
		,金額10
		,金額11
		,金額12
		,金額13
		,平均月額
		,平均構成比
		,構成比前年同月
		,構成比当月
		)
		(	
		
				SELECT
					SESSIONID,作成日時,
					@KigyoCd,
					99999,'総合計', 
					合計CD,合計名称,
					経費CD,
					集計科目CD,集計科目名称,
					科目CD,科目名称,
					行番号1,行番号2,
					SUM(金額1),SUM(金額2),SUM(金額3),SUM(金額4),SUM(金額5),
					SUM(金額6),SUM(金額7),SUM(金額8),SUM(金額9),SUM(金額10),
					SUM(金額11),SUM(金額12),SUM(金額13),
					0,0,0,0

					FROM SVF_損益計算書_12 

					WHERE
						SESSIONID=CONVERT(varchar,@varSessionID) AND 
						作成日時=CONVERT(varchar,@varSysDate) 
					
					GROUP BY 
					SESSIONID,作成日時,合計CD,合計名称,
					経費CD,集計科目CD,集計科目名称,
					科目CD,科目名称,行番号1,行番号2
		)

			IF @@error <> 0 GOTO Error_RollBack

		END

/*------------------------------------------------------------------------*/
/* 					平均月額			                              	*/
/*				売上高が0でないものの平均値をとる					*/
/*------------------------------------------------------------------------*/

DECLARE main_cursor CURSOR FOR

	SELECT 
		店舗CD,
		CASE WHEN ISNULL(金額2,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額3,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額4,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額5,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額6,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額7,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額8,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額9,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額10,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額11,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額12,0)=0 THEN 0 ELSE 1 END+
		CASE WHEN ISNULL(金額13,0)=0 THEN 0 ELSE 1 END
	FROM SVF_損益計算書_12 
	WHERE	SESSIONID=CONVERT(varchar,@varSessionID) AND 
			作成日時=CONVERT(varchar,@varSysDate) AND
			企業CD = @KigyoCd AND
			合計CD=1

-- カーソルオープン
OPEN main_cursor

FETCH NEXT FROM main_cursor

INTO  
@intTenpoCd_cur,
@intUriageCnt_cur


-- カーソルステータスが0になるまで
WHILE @@FETCH_STATUS=0

BEGIN

	UPDATE SVF_損益計算書_12
	SET 
		平均月額=
			CASE 
				WHEN ISNULL(金額2+金額3+金額4+金額5+金額6+金額7+金額8+金額9+金額10+金額11+金額12+金額13,0)=0 THEN 0
				WHEN ISNULL(@intUriageCnt_cur,0)=0 THEN 0
				ELSE ISNULL(金額2+金額3+金額4+金額5+金額6+金額7+金額8+金額9+金額10+金額11+金額12+金額13,0)/@intUriageCnt_cur
			END

	FROM SVF_損益計算書_12
	
	WHERE	SVF_損益計算書_12.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			SVF_損益計算書_12.作成日時=CONVERT(varchar,@varSysDate) AND
			SVF_損益計算書_12.企業CD = @KigyoCd AND
			SVF_損益計算書_12.店舗CD = @intTenpoCd_cur

	IF @@error <> 0 GOTO Error_RollBack

	FETCH NEXT FROM main_cursor

	INTO  
	@intTenpoCd_cur,
	@intUriageCnt_cur

END

--カーソルクローズ
CLOSE main_cursor

DEALLOCATE main_cursor

/*------------------------------------------------------------------------*/
/* 				平均・前年同月・当月構成比		                              	*/
/*------------------------------------------------------------------------*/

	UPDATE SVF_損益計算書_12
	SET 
		平均構成比=
			CASE 
				WHEN ISNULL(SVF_損益計算書_12.平均月額,0)=0 OR ISNULL(売上高.平均月額,0)=0 THEN 0
				ELSE ISNULL(SVF_損益計算書_12.平均月額,0)/ISNULL(売上高.平均月額,0)*100
			END,
		構成比前年同月=
			CASE 
				WHEN ISNULL(SVF_損益計算書_12.金額1,0)=0  OR ISNULL(売上高.金額1,0)=0 THEN 0
				ELSE ISNULL(SVF_損益計算書_12.金額1,0)/ISNULL(売上高.金額1,0)*100
			END,
		構成比当月=
			CASE 
				WHEN ISNULL(SVF_損益計算書_12.金額13,0)=0 OR ISNULL(売上高.金額13,0)=0 THEN 0
				ELSE ISNULL(SVF_損益計算書_12.金額13,0)/ISNULL(売上高.金額13,0)*100
			END

	FROM SVF_損益計算書_12 LEFT JOIN 

	(SELECT * FROM SVF_損益計算書_12 WHERE 合計CD=1) 売上高 ON

	(SVF_損益計算書_12.店舗CD = 売上高.店舗CD) AND 
	(SVF_損益計算書_12.企業CD = 売上高.企業CD) AND 
	(SVF_損益計算書_12.作成日時 = 売上高.作成日時) AND 
	(SVF_損益計算書_12.SESSIONID = 売上高.SESSIONID)

	WHERE	SVF_損益計算書_12.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			SVF_損益計算書_12.作成日時=CONVERT(varchar,@varSysDate) AND 
			SVF_損益計算書_12.企業CD=@KigyoCd


	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					金額/1000			                              	*/
/*------------------------------------------------------------------------*/

	UPDATE SVF_損益計算書_12
	SET 
	金額1=CASE WHEN ISNULL(金額1,0)=0 THEN 0 ELSE CAST(ROUND(金額1/1000, 0) AS NUMERIC(9)) END,
	金額2=CASE WHEN ISNULL(金額2,0)=0 THEN 0 ELSE CAST(ROUND(金額2/1000, 0) AS NUMERIC(9)) END,
	金額3=CASE WHEN ISNULL(金額3,0)=0 THEN 0 ELSE CAST(ROUND(金額3/1000, 0) AS NUMERIC(9)) END,
	金額4=CASE WHEN ISNULL(金額4,0)=0 THEN 0 ELSE CAST(ROUND(金額4/1000, 0) AS NUMERIC(9)) END,
	金額5=CASE WHEN ISNULL(金額5,0)=0 THEN 0 ELSE CAST(ROUND(金額5/1000, 0) AS NUMERIC(9)) END,
	金額6=CASE WHEN ISNULL(金額6,0)=0 THEN 0 ELSE CAST(ROUND(金額6/1000, 0) AS NUMERIC(9)) END,
	金額7=CASE WHEN ISNULL(金額7,0)=0 THEN 0 ELSE CAST(ROUND(金額7/1000, 0) AS NUMERIC(9)) END,
	金額8=CASE WHEN ISNULL(金額8,0)=0 THEN 0 ELSE CAST(ROUND(金額8/1000, 0) AS NUMERIC(9)) END,
	金額9=CASE WHEN ISNULL(金額9,0)=0 THEN 0 ELSE CAST(ROUND(金額9/1000, 0) AS NUMERIC(9)) END,
	金額10=CASE WHEN ISNULL(金額10,0)=0 THEN 0 ELSE CAST(ROUND(金額10/1000, 0) AS NUMERIC(9)) END,
	金額11=CASE WHEN ISNULL(金額11,0)=0 THEN 0 ELSE CAST(ROUND(金額11/1000, 0) AS NUMERIC(9)) END,
	金額12=CASE WHEN ISNULL(金額12,0)=0 THEN 0 ELSE CAST(ROUND(金額12/1000, 0) AS NUMERIC(9)) END,
	金額13=CASE WHEN ISNULL(金額13,0)=0 THEN 0 ELSE CAST(ROUND(金額13/1000, 0) AS NUMERIC(9)) END,
	平均月額=CASE WHEN ISNULL(平均月額,0)=0 THEN 0 ELSE CAST(ROUND(平均月額/1000, 0) AS NUMERIC(9)) END

	FROM SVF_損益計算書_12
	
	WHERE	SVF_損益計算書_12.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			SVF_損益計算書_12.作成日時=CONVERT(varchar,@varSysDate) AND 
			SVF_損益計算書_12.企業CD=@KigyoCd

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					最終処理				                              */
/*------------------------------------------------------------------------*/

/* コミット */
	COMMIT TRANSACTION		

/* ワークファイルから値をゲット(データ存在チェックのため) */

	SET @intRecCnt=0

	SELECT @intRecCnt = COUNT(*) FROM SVF_損益計算書_12
	WHERE SESSIONID = @varSessionID AND 作成日時 = @varSysDate AND 企業CD=@KigyoCd

	IF @intRecCnt=0
		BEGIN
		/*データなし */
			RETURN -100
		END
	ELSE
		BEGIN
		/*正常 */
			RETURN 0
		END



/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN 99

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

