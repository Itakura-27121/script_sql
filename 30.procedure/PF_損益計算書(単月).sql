SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PF_損益計算書単月
GO

CREATE  PROCEDURE PF_損益計算書単月
	 @varSessionID		varchar(20)		--ｾｯｼｮﾝID
	,@varSysDate			varchar(19)		--作成日時
	,@KigyoCd 			int			--企業ｺｰﾄﾞ
	,@TenpoCd  			varchar(4000) 	--店舗ｺｰﾄﾞ
	,@varNen 			varchar(7)		--対象年月
	,@varDateF 			varchar(10)		--対象日付FROM
	,@varDateT 			varchar(10)		--対象日付TO
	,@varRuiNenF			varchar(7)		--累計対象年月FROM
	,@varRuiNenT			varchar(7)		--累計対象年月TO→対象年月
	,@varRuiDateF 		varchar(10)		--累計日付FROM
	,@varRuiDateT 		varchar(10)		--累計日付TO→対象日付TO
	,@NoSelect			int			--店舗選択なしﾌﾗｸﾞ
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PF_損益計算書単月
//  版数		: 001
//  機能概要		: WF_損益計算書単月作成
//  引数		: @varSessionID  varchar(20)	ｾｯｼｮﾝID
//  			: @varSysDate	    varchar(19)	作成日時
//  			: @KigyoCd	    int			企業ｺｰﾄﾞ
//  			: @TenpoCd	    varchar(4000)	店舗ｺｰﾄﾞ
//  			: @varNen	    varchar(7)		対象年月
//  			: @varDateF	    varchar(10)	対象日付FROM
//  			: @varDateT	    varchar(10)	対象日付TO
//  			: @varRuiNenF    varchar(7)		累計対象年月FROM
//  			: @varRuiNenT    varchar(7)		累計対象年月TO
//  			: @varRuiDateF   varchar(10)	累計日付FROM
//  			: @varRuiDateT   varchar(10)	累計日付TO
//  			: @NoSelect	    int			店舗選択なしﾌﾗｸﾞ
//  戻り値		: 0:正常・-100:データなし・99:エラー
//  備考		: 
//  更新履歴　	: 2002/01/24 Rev1.0.0 by 林田
//  更新履歴　	: 2003/11/25 Rev3.11.25 売上原価を経費項目<>1で取得するように修正 by 山村
//  更新履歴　	: 2009/02/05 Rev9.2.5 集計科目に集計値がセットされないバグ修正 by M.Iiduka
//  更新履歴　	: 2009/03/16 Rev9.3.16 集計科目に集計値が"0"セットされるバグ修正 by M.Iiduka
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*---------------*/
/*	定義	 	*/
/*---------------*/
DECLARE @agstrQuery		varchar(4000)		--SQL文字列

DECLARE @agstrZenDateF		varchar(10)		--前年FROM
DECLARE @agstrZenDateT		varchar(10)		--前年TO
DECLARE @agstrZenNen		varchar(7)		--前年月
DECLARE @agstrRuiZenDateF	varchar(10)		--累計前年月日FROM
DECLARE @agstrRuiZenDateT	varchar(10)		--累計前年月日TO
DECLARE @agstrRuiZenNenF	varchar(7)		--累計前年月FROM
DECLARE @agstrRuiZenNenT	varchar(7)		--累計前年月TO

DECLARE @agstrYokuNen		varchar(7)		--翌年月
DECLARE @agstrZenYokuNen	varchar(7)		--前翌年月

DECLARE @ZaikoFLG			int			--在庫フラグ
DECLARE @ZaikoNengetu		varchar(7)		--在庫コントロール.締年月
DECLARE @ZaikoTanka		int			--在庫コントロール.単価計算区分
DECLARE @ZaikoTankaNM		varchar(20)		--在庫コントロール.単価計算名称
DECLARE @intRecCnt		int			--データ存在チェック用SESSION変数
DECLARE @intIndex 			int			--文字列開始インデックス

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

--前累計年月日セット
	SET @agstrRuiZenDateF=CONVERT(VARCHAR,DATEADD(YEAR,-1,@varRuiDateF), 111)
	SET @agstrRuiZenDateT=CONVERT(VARCHAR,DATEADD(YEAR,-1,@varRuiDateT), 111)

--前累計年月セット
	SET @agstrRuiZenNenF=CONVERT(VARCHAR,DATEADD(YEAR,-1,@varRuiNenF + '/01'), 111)
	SET @agstrRuiZenNenT=CONVERT(VARCHAR,DATEADD(YEAR,-1,@varRuiNenT + '/01'), 111)

--選択店舗をテーブルに格納
CREATE TABLE #選択店舗(
    企業CD numeric(8,0),
    店舗CD numeric(4,0),
    店舗名称 varchar(50)
)

SET @intIndex = CHARINDEX(',',@TenpoCd)
WHILE @intIndex <> 0 
	BEGIN
	INSERT INTO #選択店舗 
	SELECT 
	@KigyoCd,LEFT(@TenpoCd,@intIndex-1),店舗名称
	FROM M_店舗 WHERE 企業CD=@KigyoCd AND 店舗CD=LEFT(@TenpoCd,@intIndex-1)
	SET @TenpoCd = RIGHT(@TenpoCd,LEN(@TenpoCd)-@intIndex)
	SET @intIndex = CHARINDEX(',',@TenpoCd)
	END
INSERT INTO #選択店舗 
	SELECT 
	@KigyoCd,@TenpoCd,店舗名称
	FROM M_店舗 WHERE 企業CD=@KigyoCd AND 店舗CD=@TenpoCd


BEGIN TRANSACTION	/* トランザクション */	

/*------------------------------------------------------------------------*/
/* 					売上原価使用ファイル設定                              		*/
/*------------------------------------------------------------------------*/

--翌月セット
	SET @agstrYokuNen=CONVERT(VARCHAR,DATEADD(MONTH,-1,@varNen + '/01'), 111)
	SET @agstrZenYokuNen=CONVERT(VARCHAR,DATEADD(MONTH,-1,@agstrZenNen + '/01'), 111)

--在庫コントロールゲット

SELECT @ZaikoNengetu = 
	CASE WHEN 締年月 IS NULL THEN '1900/01' ELSE 締年月 END,
	@ZaikoTanka = 単価計算区分,
	@ZaikoTankaNM =
	CASE WHEN 単価計算区分=0 THEN '当月末最終仕入単価' ELSE '当月末月別総平均単価' END
FROM M_在庫ｺﾝﾄﾛｰﾙ WHERE 企業CD = @KigyoCd

IF @ZaikoNengetu >= @varNen
	BEGIN
		--履歴ファイル使用
		SET @ZaikoFLG=1
	END
ELSE
	BEGIN
		--在庫ファイル使用
		SET @ZaikoFLG=0
	END

/*------------------------------------------------------------------------*/
/* 					売上高作成				                              */
/*		処理内容:日別売上ファイル(純売上)・日別予算ファイル(金額)を抽出	  		*/
/*------------------------------------------------------------------------*/

	INSERT INTO WF_損益計算書単月

	(SESSIONID,作成日時,企業CD,店舗CD,店舗名称,
			合計CD,合計名称,経費CD,
			集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
			単月前年,単月予算,単月実績,単月前年比,単月予算比,
			累計前年,累計予算,累計実績,累計前年比,累計予算比)

	SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
		#選択店舗.企業CD,#選択店舗.店舗CD,#選択店舗.店舗名称,
		1,CONVERT(varchar,'売上高'),0,0,null,0,null,0,0,
		ISNULL(前年日別.売上,0),
		ISNULL(日別予算.売上,0),
		ISNULL(日別売上.売上,0),
		CASE 
			WHEN ISNULL(日別売上.売上,0)=0 OR ISNULL(前年日別.売上,0)=0 THEN 0 
			ELSE ISNULL(日別売上.売上,0)/ISNULL(前年日別.売上,0)*100
		END,
		CASE 
			WHEN ISNULL(日別売上.売上,0)=0 OR ISNULL(日別予算.売上,0)=0 THEN 0 
			ELSE ISNULL(日別売上.売上,0)/ISNULL(日別予算.売上,0)*100
		END,

		ISNULL(前年日別累計.売上,0),
		ISNULL(日別予算累計.売上,0),
		ISNULL(日別売上累計.売上,0),
		CASE 
			WHEN ISNULL(日別売上累計.売上,0)=0 OR ISNULL(前年日別累計.売上,0)=0 THEN 0 
			ELSE ISNULL(日別売上累計.売上,0)/ISNULL(前年日別累計.売上,0)*100
		END,
		CASE 
			WHEN ISNULL(日別売上累計.売上,0)=0 OR ISNULL(日別予算累計.売上,0)=0 THEN 0 
			ELSE ISNULL(日別売上累計.売上,0)/ISNULL(日別予算累計.売上,0)*100
		END

	FROM #選択店舗

	LEFT JOIN
		(SELECT 企業CD,店舗CD,SUM(純売上) AS 売上
		FROM A_日別売上F
		WHERE 売上日 BETWEEN CONVERT(varchar,@varRuiDateF) AND CONVERT(varchar,@varRuiDateT)
		GROUP BY 企業CD,店舗CD) 日別売上累計
	ON #選択店舗.企業CD=日別売上累計.企業CD AND #選択店舗.店舗CD=日別売上累計.店舗CD

	LEFT JOIN
		(SELECT 企業CD,店舗CD,SUM(金額) AS 売上
		FROM A_日別売上予算F
		WHERE 売上日 BETWEEN CONVERT(varchar,@varRuiDateF) AND CONVERT(varchar,@varRuiDateT)
		GROUP BY 企業CD,店舗CD) 日別予算累計
	ON #選択店舗.企業CD=日別予算累計.企業CD AND #選択店舗.店舗CD=日別予算累計.店舗CD

	LEFT JOIN
		(SELECT 企業CD,店舗CD,SUM(純売上) AS 売上
		FROM A_日別売上F
		WHERE 売上日 BETWEEN CONVERT(varchar,@agstrRuiZenDateF) AND CONVERT(varchar,@agstrRuiZenDateT)
		GROUP BY 企業CD,店舗CD) 前年日別累計
	ON #選択店舗.企業CD=前年日別累計.企業CD AND #選択店舗.店舗CD=前年日別累計.店舗CD

	LEFT JOIN
		(SELECT 企業CD,店舗CD,SUM(純売上) AS 売上
		FROM A_日別売上F
		WHERE 売上日 BETWEEN CONVERT(varchar,@varDateF) AND CONVERT(varchar,@varDateT)
		GROUP BY 企業CD,店舗CD) 日別売上
	ON #選択店舗.企業CD=日別売上.企業CD AND #選択店舗.店舗CD=日別売上.店舗CD

	LEFT JOIN
		(SELECT 企業CD,店舗CD,SUM(金額) AS 売上
		FROM A_日別売上予算F
		WHERE 売上日 BETWEEN CONVERT(varchar,@varDateF) AND CONVERT(varchar,@varDateT)
		GROUP BY 企業CD,店舗CD) 日別予算
	ON #選択店舗.企業CD=日別予算.企業CD AND #選択店舗.店舗CD=日別予算.店舗CD

	LEFT JOIN
		(SELECT 企業CD,店舗CD,SUM(純売上) AS 売上
		FROM A_日別売上F
		WHERE 売上日 BETWEEN CONVERT(varchar,@agstrZenDateF) AND CONVERT(varchar,@agstrZenDateT)
		GROUP BY 企業CD,店舗CD) 前年日別
	ON #選択店舗.企業CD=前年日別.企業CD AND #選択店舗.店舗CD=前年日別.店舗CD

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------------------*/
/* 					売上原価作成									*/
/*		処理内容:経費予算ファイル(予算)・									*/
/*				在庫コントロールファイルより締年月を判定し、在庫ファイルまたは			*/
/*				在庫履歴ファイルより(金額)を抽出							*/
/*------------------------------------------------------------------------------------*/

	SET  @agstrQuery ='

		INSERT INTO WF_損益計算書単月

		(SESSIONID,作成日時,企業CD,店舗CD,店舗名称,
				合計CD,合計名称,経費CD,
				集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
				単月前年,単月予算,単月実績,単月前年比,単月予算比)

		SELECT ' + '''' + @varSessionID + '''' + ',' + '''' + @varSysDate + '''' + ',' +
			'#選択店舗.企業CD,#選択店舗.店舗CD,#選択店舗.店舗名称,' +
			'2,' +  '''' + '売上原価' + '''' + ',0,0,null,0,null,0,0,
			ISNULL(在庫前年.原価,0),
			ISNULL(経費予算.経費,0),
			ISNULL(在庫当年.原価,0),
			CASE 
				WHEN ISNULL(在庫当年.原価,0)=0 OR ISNULL(在庫前年.原価,0)=0 THEN 0 
				ELSE ISNULL(在庫当年.原価,0)/ISNULL(在庫前年.原価,0)*100
			END,
			CASE 
				WHEN ISNULL(在庫当年.原価,0)=0 OR ISNULL(経費予算.経費,0)=0 THEN 0 
				ELSE ISNULL(在庫当年.原価,0)/ISNULL(経費予算.経費,0)*100
			END

		FROM #選択店舗 '

		--在庫ファイル当月分
		IF @ZaikoFLG=0

			BEGIN

			SET @agstrQuery = @agstrQuery + 

			'LEFT JOIN
				(
				SELECT G_在庫F.企業CD,G_在庫F.店舗CD,
				SUM(
					(CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月移動出庫金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月移動出庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月売上出庫金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月売上出庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月入力出庫金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月入力出庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月ﾒﾆｭｰ廃棄金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月ﾒﾆｭｰ廃棄金額
						ELSE 0
					END+
					CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月食材廃棄金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月食材廃棄金額
						ELSE 0
					END+
					CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月棚卸出庫金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月棚卸出庫金額
						ELSE 0
					END)-
					(CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月本部移動入庫金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月本部移動入庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月=' + '''' + @varNen + '''' + ' THEN 当月移動入庫金額
						WHEN 年月=' + '''' + @agstrYokuNen + '''' + ' THEN 翌月移動入庫金額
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
				ON #選択店舗.企業CD=在庫当年.企業CD AND #選択店舗.店舗CD=在庫当年.店舗CD

			LEFT JOIN
				(
				SELECT 
					G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,
					SUM(((当月移動出庫数+当月売上出庫数+当月入力出庫数+
					当月ﾒﾆｭｰ廃棄数+当月食材廃棄数+
					当月棚卸出庫数)-(当月本部移動入庫数+
					当月移動入庫数))* ' + @ZaikoTankaNM + ') AS 原価
				FROM ((G_在庫履歴F 
				LEFT JOIN M_企業食材 ON 
				(G_在庫履歴F.企業食材CD = M_企業食材.企業食材CD) AND (G_在庫履歴F.企業CD = M_企業食材.企業CD)) 
				LEFT JOIN M_大分類 ON 
				(M_企業食材.企業CD = M_大分類.企業CD) AND (M_企業食材.大分類CD = M_大分類.大分類CD)) 
				LEFT JOIN M_科目 ON 
				(M_大分類.科目CD = M_科目.科目CD) AND (M_大分類.企業CD = M_科目.企業CD)
				WHERE 年月=' + '''' + @agstrZenNen + '''' + ' AND M_科目.経費区分<>1
				GROUP BY G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,年月
				) 在庫前年
				ON #選択店舗.企業CD=在庫前年.企業CD AND #選択店舗.店舗CD=在庫前年.店舗CD '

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
					当月移動入庫数))*' + @ZaikoTankaNM + ') AS 原価
					FROM ((G_在庫履歴F 
					LEFT JOIN M_企業食材 ON 
					(G_在庫履歴F.企業食材CD = M_企業食材.企業食材CD) AND (G_在庫履歴F.企業CD = M_企業食材.企業CD)) 
					LEFT JOIN M_大分類 ON 
					(M_企業食材.企業CD = M_大分類.企業CD) AND (M_企業食材.大分類CD = M_大分類.大分類CD)) 
					LEFT JOIN M_科目 ON 
					(M_大分類.科目CD = M_科目.科目CD) AND (M_大分類.企業CD = M_科目.企業CD)
				WHERE 年月=' + '''' + @varNen + '''' + ' AND M_科目.経費区分<>1
				GROUP BY G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,年月) 在庫当年
			ON #選択店舗.企業CD=在庫当年.企業CD AND #選択店舗.店舗CD=在庫当年.店舗CD
	
			LEFT JOIN
				(SELECT 
					G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,
					SUM(((当月移動出庫数+当月売上出庫数+当月入力出庫数+
					当月ﾒﾆｭｰ廃棄数+当月食材廃棄数+
					当月棚卸出庫数)-(当月本部移動入庫数+
					当月移動入庫数))*' + @ZaikoTankaNM + ') AS 原価
				FROM ((G_在庫履歴F 
				LEFT JOIN M_企業食材 ON 
				(G_在庫履歴F.企業食材CD = M_企業食材.企業食材CD) AND (G_在庫履歴F.企業CD = M_企業食材.企業CD)) 
				LEFT JOIN M_大分類 ON 
				(M_企業食材.企業CD = M_大分類.企業CD) AND (M_企業食材.大分類CD = M_大分類.大分類CD)) 
				LEFT JOIN M_科目 ON 
				(M_大分類.科目CD = M_科目.科目CD) AND (M_大分類.企業CD = M_科目.企業CD)
				WHERE 年月=' + '''' + @agstrZenNen + '''' + ' AND M_科目.経費区分<>1
				GROUP BY G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,年月) 在庫前年
			ON #選択店舗.企業CD=在庫前年.企業CD AND #選択店舗.店舗CD=在庫前年.店舗CD '
	
			END

			SET @agstrQuery = @agstrQuery + '

			LEFT JOIN
				(SELECT M_科目.企業CD, F_経費予算F.店舗CD,SUM(F_経費予算F.予算金額) AS 経費
				FROM M_科目 INNER JOIN F_経費予算F
				ON (M_科目.企業CD = F_経費予算F.企業CD) AND (M_科目.科目CD = F_経費予算F.科目CD)
				WHERE F_経費予算F.年月=' + '''' + @varNen + '''' + '
				AND M_科目.経費区分<>1
				GROUP BY M_科目.企業CD,F_経費予算F.店舗CD,F_経費予算F.年月) 経費予算
			ON #選択店舗.企業CD=経費予算.企業CD AND #選択店舗.店舗CD=経費予算.店舗CD'

	exec(@agstrQuery)

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------------------*/
/* 					売上原価作成									*/
/*		処理内容:経費予算ファイル(予算)・									*/
/*				在庫コントロールファイルより締年月を判定し、在庫ファイルまたは			*/
/*				在庫履歴ファイルより(金額)を抽出 累計実績編					*/
/*------------------------------------------------------------------------------------*/

	UPDATE WF_損益計算書単月
	SET 
		累計実績=ISNULL(在庫累計当年.原価,0)

	FROM WF_損益計算書単月 
	LEFT JOIN #選択店舗 ON WF_損益計算書単月.企業CD=#選択店舗.企業CD AND WF_損益計算書単月.店舗CD=#選択店舗.店舗CD

	--在庫履歴ファイル+在庫ファイル当月分+在庫ファイル翌月分(在庫ファイルの年月<=対象年月-1月のとき)

	LEFT JOIN
		(
		SELECT 在庫.企業CD,在庫.店舗CD,
		ISNULL(履歴.原価,0)+ISNULL(在庫.原価,0)+ISNULL(翌月在庫.原価,0) AS 原価
		FROM 
		(
		SELECT G_在庫F.企業CD,G_在庫F.店舗CD,
			SUM(
				(CASE
					WHEN 年月=@varNen THEN 当月移動出庫金額
					WHEN 年月=@agstrYokuNen THEN 翌月移動出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@varNen THEN 当月売上出庫金額
					WHEN 年月=@agstrYokuNen THEN 翌月売上出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@varNen THEN 当月入力出庫金額
					WHEN 年月=@agstrYokuNen THEN 翌月入力出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@varNen THEN 当月ﾒﾆｭｰ廃棄金額
					WHEN 年月=@agstrYokuNen THEN 翌月ﾒﾆｭｰ廃棄金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@varNen THEN 当月食材廃棄金額
					WHEN 年月=@agstrYokuNen THEN 翌月食材廃棄金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@varNen THEN 当月棚卸出庫金額
					WHEN 年月=@agstrYokuNen THEN 翌月棚卸出庫金額
					ELSE 0
				END)-
				(CASE
					WHEN 年月=@varNen THEN 当月本部移動入庫金額
					WHEN 年月=@agstrYokuNen THEN 翌月本部移動入庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@varNen THEN 当月移動入庫金額
					WHEN 年月=@agstrYokuNen THEN 翌月移動入庫金額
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
		)
		在庫 
		LEFT JOIN
			(
			SELECT G_在庫F.企業CD,G_在庫F.店舗CD,
				SUM(
					(CASE
						WHEN 年月<=@agstrYokuNen THEN 当月移動出庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月<=@agstrYokuNen THEN 当月売上出庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月<=@agstrYokuNen THEN 当月入力出庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月<=@agstrYokuNen THEN 当月ﾒﾆｭｰ廃棄金額
						ELSE 0
					END+
					CASE
						WHEN 年月<=@agstrYokuNen THEN 当月食材廃棄金額
						ELSE 0
					END+
					CASE
						WHEN 年月<=@agstrYokuNen THEN 当月棚卸出庫金額
						ELSE 0
					END)-
					(CASE
						WHEN 年月<=@agstrYokuNen THEN 当月本部移動入庫金額
						ELSE 0
					END+
					CASE
						WHEN 年月<=@agstrYokuNen THEN 当月移動入庫金額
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
			)
			翌月在庫 
			ON (在庫.店舗CD=翌月在庫.店舗CD) AND
			 (在庫.企業CD = 翌月在庫.企業CD)
			LEFT JOIN
			(
				SELECT G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,
					SUM(((当月移動出庫数+当月売上出庫数+当月入力出庫数+
					当月ﾒﾆｭｰ廃棄数+当月食材廃棄数+
					当月棚卸出庫数)-(当月本部移動入庫数+
					当月移動入庫数))*(CASE WHEN @ZaikoTanka=0 THEN 当月末最終仕入単価 ELSE 当月末月別総平均単価 END)) AS 原価
				FROM ((G_在庫履歴F 
				LEFT JOIN M_企業食材 ON 
				(G_在庫履歴F.企業食材CD = M_企業食材.企業食材CD) AND (G_在庫履歴F.企業CD = M_企業食材.企業CD)) 
				LEFT JOIN M_大分類 ON 
				(M_企業食材.企業CD = M_大分類.企業CD) AND (M_企業食材.大分類CD = M_大分類.大分類CD)) 
				LEFT JOIN M_科目 ON 
				(M_大分類.科目CD = M_科目.科目CD) AND (M_大分類.企業CD = M_科目.企業CD)
				WHERE (年月 BETWEEN @varRuiNenF AND @varRuiNenT) AND M_科目.経費区分<>1
				GROUP BY G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD
			)
			履歴 
			ON (在庫.店舗CD=履歴.店舗CD) AND
			 (在庫.企業CD = 履歴.企業CD)
			) 在庫累計当年
			ON WF_損益計算書単月.企業CD=在庫累計当年.企業CD AND WF_損益計算書単月.店舗CD=在庫累計当年.店舗CD

	WHERE 
		SESSIONID=@varSessionID AND 
		作成日時=@varSysDate AND
		合計CD=2

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------------------*/
/* 					売上原価作成									*/
/*		処理内容:経費予算ファイル(予算)・									*/
/*				在庫コントロールファイルより締年月を判定し、在庫ファイルまたは			*/
/*				在庫履歴ファイルより(金額)を抽出 前年累計編					*/
/*------------------------------------------------------------------------------------*/


	UPDATE WF_損益計算書単月
	SET 
		累計前年=ISNULL(在庫累計前年.原価,0),
		累計前年比=
			CASE 
				WHEN ISNULL(WF_損益計算書単月.累計実績,0)=0 OR ISNULL(在庫累計前年.原価,0)=0 THEN 0 
				ELSE ISNULL(WF_損益計算書単月.累計実績,0)/ISNULL(在庫累計前年.原価,0)*100
			END

	FROM WF_損益計算書単月 
	LEFT JOIN #選択店舗 ON WF_損益計算書単月.企業CD=#選択店舗.企業CD AND WF_損益計算書単月.店舗CD=#選択店舗.店舗CD 

	--在庫履歴ファイル+在庫ファイル当月分+在庫ファイル翌月分(在庫ファイルの年月<=対象年月-1月のとき)

	LEFT JOIN
	(
		SELECT 在庫.企業CD,在庫.店舗CD,
		履歴.原価+在庫.原価 AS 原価
		FROM 
		(
		SELECT G_在庫F.企業CD,G_在庫F.店舗CD,
			SUM(
				(CASE
					WHEN 年月=@agstrZenNen THEN 当月移動出庫金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月移動出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@agstrZenNen THEN 当月売上出庫金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月売上出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@agstrZenNen THEN 当月入力出庫金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月入力出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@agstrZenNen THEN 当月ﾒﾆｭｰ廃棄金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月ﾒﾆｭｰ廃棄金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@agstrZenNen THEN 当月食材廃棄金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月食材廃棄金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@agstrZenNen THEN 当月棚卸出庫金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月棚卸出庫金額
					ELSE 0
				END)-
				(CASE
					WHEN 年月=@agstrZenNen THEN 当月本部移動入庫金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月本部移動入庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月=@agstrZenNen THEN 当月移動入庫金額
					WHEN 年月=@agstrZenYokuNen THEN 翌月移動入庫金額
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
		)
		在庫 
		LEFT JOIN
		(
		SELECT G_在庫F.企業CD,G_在庫F.店舗CD,
			SUM(
				(CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月移動出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月売上出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月入力出庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月ﾒﾆｭｰ廃棄金額
					ELSE 0
				END+
				CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月食材廃棄金額
					ELSE 0
				END+
				CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月棚卸出庫金額
					ELSE 0
				END)-
				(CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月本部移動入庫金額
					ELSE 0
				END+
				CASE
					WHEN 年月<=@agstrZenYokuNen THEN 当月移動入庫金額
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
		)
		翌月在庫 
		ON (在庫.店舗CD=翌月在庫.店舗CD) AND
		 (在庫.企業CD = 翌月在庫.企業CD)
		LEFT JOIN
		(
			SELECT G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD,
				SUM(((当月移動出庫数+当月売上出庫数+当月入力出庫数+
				当月ﾒﾆｭｰ廃棄数+当月食材廃棄数+
				当月棚卸出庫数)-(当月本部移動入庫数+
				当月移動入庫数))*(CASE WHEN @ZaikoTanka=0 THEN 当月末最終仕入単価 ELSE 当月末月別総平均単価 END)) AS 原価
			FROM ((G_在庫履歴F 
			LEFT JOIN M_企業食材 ON 
			(G_在庫履歴F.企業食材CD = M_企業食材.企業食材CD) AND (G_在庫履歴F.企業CD = M_企業食材.企業CD)) 
			LEFT JOIN M_大分類 ON 
			(M_企業食材.企業CD = M_大分類.企業CD) AND (M_企業食材.大分類CD = M_大分類.大分類CD)) 
			LEFT JOIN M_科目 ON 
			(M_大分類.科目CD = M_科目.科目CD) AND (M_大分類.企業CD = M_科目.企業CD)
			WHERE (年月 BETWEEN @agstrRuiZenNenF AND @agstrRuiZenNenT) AND  M_科目.経費区分<>1
			GROUP BY G_在庫履歴F.企業CD,G_在庫履歴F.店舗CD
		)
		履歴 
		ON (在庫.店舗CD=履歴.店舗CD) AND
		 (在庫.企業CD = 履歴.企業CD)
	) 在庫累計前年
	ON WF_損益計算書単月.企業CD=在庫累計前年.企業CD AND WF_損益計算書単月.店舗CD=在庫累計前年.店舗CD

	WHERE 
		SESSIONID=@varSessionID AND 
		作成日時=@varSysDate AND
		合計CD=2

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------------------*/
/* 					売上原価作成									*/
/*		処理内容:経費予算ファイル(予算)・									*/
/*				在庫コントロールファイルより締年月を判定し、在庫ファイルまたは			*/
/*				在庫履歴ファイルより(金額)を抽出 累計予算編					*/
/*------------------------------------------------------------------------------------*/

	UPDATE WF_損益計算書単月
	SET 
		累計予算=ISNULL(経費予算累計.経費,0),
		累計予算比=
			CASE 
				WHEN ISNULL(WF_損益計算書単月.累計実績,0)=0 OR ISNULL(経費予算累計.経費,0)=0 THEN 0 
				ELSE ISNULL(WF_損益計算書単月.累計実績,0)/ISNULL(経費予算累計.経費,0)*100
			END

	FROM WF_損益計算書単月 
	LEFT JOIN #選択店舗 ON WF_損益計算書単月.企業CD=#選択店舗.企業CD AND WF_損益計算書単月.店舗CD=#選択店舗.店舗CD

	LEFT JOIN
		(SELECT M_科目.企業CD, F_経費予算F.店舗CD,SUM(F_経費予算F.予算金額) AS 経費
		FROM M_科目 INNER JOIN F_経費予算F
		ON (M_科目.企業CD = F_経費予算F.企業CD) AND (M_科目.科目CD = F_経費予算F.科目CD)
		WHERE F_経費予算F.年月 BETWEEN @varRuiNenF AND @varRuiNenT
		AND M_科目.経費区分<>1
		GROUP BY M_科目.企業CD,F_経費予算F.店舗CD) 経費予算累計
	ON WF_損益計算書単月.企業CD=経費予算累計.企業CD AND WF_損益計算書単月.店舗CD=経費予算累計.店舗CD 

	 WHERE 
		SESSIONID=@varSessionID AND 
		作成日時=@varSysDate AND
		合計CD=2

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					売上総利益作成			                              */
/*------------------------------------------------------------------------*/

	INSERT INTO WF_損益計算書単月

	(SESSIONID,作成日時,企業CD,店舗CD,店舗名称,
			合計CD,合計名称,経費CD,
			集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
			単月前年,単月予算,単月実績,単月前年比,単月予算比,
			累計前年,累計予算,累計実績,累計前年比,累計予算比)

	SELECT 売上高.SESSIONID,
		売上高.作成日時,
		売上高.企業CD,
		売上高.店舗CD,
		売上高.店舗名称,
		3,CONVERT(varchar,'売上総利益'),0,0,null,0,null,0,0,
		売上高.単月前年-売上原価.単月前年,
		売上高.単月予算-売上原価.単月予算,
		売上高.単月実績-売上原価.単月実績,

		CASE 
			WHEN (売上高.単月実績-売上原価.単月実績)=0 OR (売上高.単月前年-売上原価.単月前年)=0 THEN 0 
			ELSE (売上高.単月実績-売上原価.単月実績)/(売上高.単月前年-売上原価.単月前年)*100
		END,

		CASE 
			WHEN (売上高.単月実績-売上原価.単月実績)=0 OR (売上高.単月予算-売上原価.単月予算)=0 THEN 0 
			ELSE (売上高.単月実績-売上原価.単月実績)/(売上高.単月予算-売上原価.単月予算)*100
		END,

		売上高.累計前年-売上原価.累計前年,
		売上高.累計予算-売上原価.累計予算,
		売上高.累計実績-売上原価.累計実績,

		CASE 
			WHEN (売上高.累計実績-売上原価.累計実績)=0 OR (売上高.累計前年-売上原価.累計前年)=0 THEN 0 
			ELSE (売上高.累計実績-売上原価.累計実績)/(売上高.累計前年-売上原価.累計前年)*100
		END,

		CASE 
			WHEN (売上高.累計実績-売上原価.累計実績)=0 OR (売上高.累計予算-売上原価.累計予算)=0 THEN 0 
			ELSE (売上高.累計実績-売上原価.累計実績)/(売上高.累計予算-売上原価.累計予算)*100
		END

		FROM 
		(SELECT * FROM WF_損益計算書単月 WHERE 合計CD=1) 売上高 INNER JOIN 
		(SELECT * FROM WF_損益計算書単月 WHERE 合計CD=2) 売上原価 ON 
		(売上高.SESSIONID = 売上原価.SESSIONID) AND
		(売上高.作成日時 = 売上原価.作成日時) AND
		(売上高.企業CD = 売上原価.企業CD) AND
		(売上高.店舗CD = 売上原価.店舗CD)
		WHERE 
		(売上高.SESSIONID=CONVERT(varchar,@varSessionID)) AND 
		(売上高.作成日時=CONVERT(varchar,@varSysDate))

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 			行番号ごとにならべた一時テーブル「科目順番」作成	                              */
/*------------------------------------------------------------------------*/

SET @Counter =0

--科目順番テーブルを作成
CREATE TABLE #科目順番(
	経費CD  numeric(1,0),
	集計科目CD numeric(4,0),
	集計科目名称 varchar(50),
	科目CD numeric(4,0),
	科目名称 varchar(50),
	集計科目行番号 numeric(3,0),
	科目行番号 numeric(3,0)
)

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

			INSERT INTO #科目順番 

			SELECT 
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

		INSERT INTO #科目順番 (
		経費CD,
		集計科目CD,
		集計科目名称,
		科目CD,
		科目名称,
		集計科目行番号,
		科目行番号)
		VALUES (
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

	INSERT INTO WF_損益計算書単月

	(SESSIONID,作成日時,企業CD,店舗CD,店舗名称,
			合計CD,合計名称,経費CD,
			集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2)

	SELECT CONVERT(varchar,@varSessionID),CONVERT(varchar,@varSysDate),
			#選択店舗.企業CD,#選択店舗.店舗CD,#選択店舗.店舗名称,
			4,null,#科目順番.経費CD,
			#科目順番.集計科目CD,#科目順番.集計科目名称,
			#科目順番.科目CD,#科目順番.科目名称,
			#科目順番.集計科目行番号,#科目順番.科目行番号
			FROM #選択店舗,#科目順番
	ORDER BY #選択店舗.企業CD,#選択店舗.店舗CD,
			#科目順番.集計科目行番号,#科目順番.科目行番号

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					明細部作成			                              	*/
/*------------------------------------------------------------------------*/

	UPDATE WF_損益計算書単月
	SET 
		単月前年=ISNULL(科目前年.実績合計,0),
		単月予算=ISNULL(科目予算.実績合計,0),
		単月実績=ISNULL(科目実績.実績合計,0),
		単月前年比=
			CASE 
				WHEN ISNULL(科目実績.実績合計,0)=0 OR ISNULL(科目前年.実績合計,0)=0 THEN 0 
				ELSE ISNULL(科目実績.実績合計,0)/ISNULL(科目前年.実績合計,0)*100
			END,
		単月予算比=
			CASE 
				WHEN ISNULL(科目実績.実績合計,0)=0 OR ISNULL(科目予算.実績合計,0)=0 THEN 0 
				ELSE ISNULL(科目実績.実績合計,0)/ISNULL(科目予算.実績合計,0)*100
			END,
		累計前年=ISNULL(累計前年.実績合計,0),
		累計予算=ISNULL(累計予算.実績合計,0),
		累計実績=ISNULL(累計実績.実績合計,0),
		累計前年比=
			CASE 
				WHEN ISNULL(累計実績.実績合計,0)=0 OR ISNULL(累計前年.実績合計,0)=0 THEN 0 
				ELSE ISNULL(累計実績.実績合計,0)/ISNULL(累計前年.実績合計,0)*100
			END,
		累計予算比=
			CASE 
				WHEN ISNULL(累計実績.実績合計,0)=0 OR ISNULL(累計予算.実績合計,0)=0 THEN 0 
				ELSE ISNULL(累計実績.実績合計,0)/ISNULL(累計予算.実績合計,0)*100
			END

	FROM WF_損益計算書単月 

	LEFT JOIN 
		(SELECT F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD, 
		SUM(F_経費実績F.実績金額) AS 実績合計
		FROM F_経費実績F
		WHERE F_経費実績F.年月日 BETWEEN CONVERT(varchar,@agstrZenDateF) AND CONVERT(varchar,@agstrZenDateT)
		GROUP BY F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD)
	科目前年 ON 
	(CASE WHEN WF_損益計算書単月.科目CD=0 THEN WF_損益計算書単月.集計科目CD ELSE WF_損益計算書単月.科目CD END=
	科目前年.科目CD) AND 
	(WF_損益計算書単月.店舗CD = 科目前年.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 科目前年.企業CD) 

	LEFT JOIN 
		(SELECT F_経費予算F.企業CD, F_経費予算F.店舗CD, F_経費予算F.科目CD, 
		F_経費予算F.予算金額 AS 実績合計
		FROM F_経費予算F
		WHERE F_経費予算F.年月=CONVERT(varchar,@varNen))
	科目予算 ON 
	(CASE WHEN WF_損益計算書単月.科目CD=0 THEN WF_損益計算書単月.集計科目CD ELSE WF_損益計算書単月.科目CD END=
	科目予算.科目CD) AND 
	(WF_損益計算書単月.店舗CD = 科目予算.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 科目予算.企業CD) 

	LEFT JOIN 
		(SELECT F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD, 
		SUM(F_経費実績F.実績金額) AS 実績合計
		FROM F_経費実績F
		WHERE F_経費実績F.年月日 BETWEEN CONVERT(varchar,@varDateF) AND CONVERT(varchar,@varDateT)
		GROUP BY F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD)
	科目実績 ON 
	(CASE WHEN WF_損益計算書単月.科目CD=0 THEN WF_損益計算書単月.集計科目CD ELSE WF_損益計算書単月.科目CD END=
	科目実績.科目CD) AND 
	(WF_損益計算書単月.店舗CD = 科目実績.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 科目実績.企業CD) 

	LEFT JOIN 
		(SELECT F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD, 
		SUM(F_経費実績F.実績金額) AS 実績合計
		FROM F_経費実績F
		WHERE F_経費実績F.年月日 BETWEEN CONVERT(varchar,@agstrRuiZenDateF) AND CONVERT(varchar,@agstrRuiZenDateT)
		GROUP BY F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD)
	累計前年 ON 
	(CASE WHEN WF_損益計算書単月.科目CD=0 THEN WF_損益計算書単月.集計科目CD ELSE WF_損益計算書単月.科目CD END=
	累計前年.科目CD) AND 
	(WF_損益計算書単月.店舗CD = 累計前年.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 累計前年.企業CD) 

	LEFT JOIN 
		(SELECT F_経費予算F.企業CD, F_経費予算F.店舗CD, F_経費予算F.科目CD, 
		SUM(F_経費予算F.予算金額) AS 実績合計
		FROM F_経費予算F
		WHERE F_経費予算F.年月 BETWEEN CONVERT(varchar,@varRuiNenF) AND CONVERT(varchar,@varRuiNenT)
		GROUP BY F_経費予算F.企業CD, F_経費予算F.店舗CD, F_経費予算F.科目CD)
	累計予算 ON 
	(CASE WHEN WF_損益計算書単月.科目CD=0 THEN WF_損益計算書単月.集計科目CD ELSE WF_損益計算書単月.科目CD END=
	累計予算.科目CD) AND 
	(WF_損益計算書単月.店舗CD = 累計予算.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 累計予算.企業CD)

	LEFT JOIN 
		(SELECT F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD, 
		SUM(F_経費実績F.実績金額) AS 実績合計
		FROM F_経費実績F
		WHERE F_経費実績F.年月日 BETWEEN CONVERT(varchar,@varRuiDateF) AND CONVERT(varchar,@varRuiDateT)
		GROUP BY F_経費実績F.企業CD, F_経費実績F.店舗CD, F_経費実績F.科目CD)
	累計実績 ON 
	(CASE WHEN WF_損益計算書単月.科目CD=0 THEN WF_損益計算書単月.集計科目CD ELSE WF_損益計算書単月.科目CD END=
	累計実績.科目CD) AND 
	(WF_損益計算書単月.店舗CD = 累計実績.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 累計実績.企業CD)
	WHERE	SESSIONID=CONVERT(varchar,@varSessionID) AND 
			作成日時=CONVERT(varchar,@varSysDate) AND
			合計CD=4

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					明細部作成(集計科目)					*/
/*------------------------------------------------------------------------*/

	UPDATE WF_損益計算書単月
	SET 
		単月前年=ISNULL(損益計算書集計科目.前年実績,0),
		単月予算=ISNULL(損益計算書集計科目.予算実績,0),
		単月実績=ISNULL(損益計算書集計科目.実績実績,0),
		単月前年比=
			CASE 
				WHEN ISNULL(損益計算書集計科目.実績実績,0)=0 OR ISNULL(損益計算書集計科目.前年実績,0)=0 THEN 0 
				ELSE ISNULL(損益計算書集計科目.実績実績,0)/ISNULL(損益計算書集計科目.前年実績,0)*100
			END,
		単月予算比=
			CASE 
				WHEN ISNULL(損益計算書集計科目.実績実績,0)=0 OR ISNULL(損益計算書集計科目.予算実績,0)=0 THEN 0 
				ELSE ISNULL(損益計算書集計科目.実績実績,0)/ISNULL(損益計算書集計科目.予算実績,0)*100
			END,
		累計前年=ISNULL(損益計算書集計科目.前年累計,0),
		累計予算=ISNULL(損益計算書集計科目.予算累計,0),
		累計実績=ISNULL(損益計算書集計科目.実績累計,0),
		累計前年比=
			CASE 
				WHEN ISNULL(損益計算書集計科目.実績累計,0)=0 OR ISNULL(損益計算書集計科目.前年累計,0)=0 THEN 0 
				ELSE ISNULL(損益計算書集計科目.実績累計,0)/ISNULL(損益計算書集計科目.前年累計,0)*100
			END,
		累計予算比=
			CASE 
				WHEN ISNULL(損益計算書集計科目.実績累計,0)=0 OR ISNULL(損益計算書集計科目.予算累計,0)=0 THEN 0 
				ELSE ISNULL(損益計算書集計科目.実績累計,0)/ISNULL(損益計算書集計科目.予算累計,0)*100
			END

	FROM WF_損益計算書単月 
			
	INNER JOIN
		(SELECT 
			SESSIONID,作成日時,企業CD,店舗CD,集計科目CD,
			SUM(単月前年) AS 前年実績,
			SUM(単月予算) AS 予算実績,
			SUM(単月実績) AS 実績実績,
			SUM(累計前年) AS 前年累計,
			SUM(累計予算) AS 予算累計,
			SUM(累計実績) AS 実績累計
		FROM WF_損益計算書単月
		WHERE 合計CD=4 AND 経費CD=0 --AND 集計科目名称 IS NULL
		GROUP BY SESSIONID,作成日時,企業CD,店舗CD,集計科目CD)
	損益計算書集計科目 ON

	(WF_損益計算書単月.集計科目CD = 損益計算書集計科目.集計科目CD) AND 
	(WF_損益計算書単月.店舗CD = 損益計算書集計科目.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 損益計算書集計科目.企業CD) AND 
	(WF_損益計算書単月.作成日時 = 損益計算書集計科目.作成日時) AND 
	(WF_損益計算書単月.SESSIONID = 損益計算書集計科目.SESSIONID)

	WHERE	WF_損益計算書単月.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			WF_損益計算書単月.作成日時=CONVERT(varchar,@varSysDate) AND
			WF_損益計算書単月.経費CD=1 AND WF_損益計算書単月.科目CD=0

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					販売管理費計作成		                              	*/
/*------------------------------------------------------------------------*/

	INSERT INTO WF_損益計算書単月

	(SESSIONID,作成日時,企業CD,店舗CD,店舗名称,
			合計CD,合計名称,経費CD,
			集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
			単月前年,単月予算,単月実績,
			単月前年比,単月予算比,
			累計前年,累計予算,累計実績,
			累計前年比,累計予算比)

		SELECT
			SESSIONID,作成日時,
			企業CD,店舗CD,店舗名称,
			5,CONVERT(varchar,'販売管理費計'),0,
			0,null,0,null,0,0,
			SUM(単月前年),
			SUM(単月予算),
			SUM(単月実績),
			CASE 
				WHEN SUM(単月実績)=0 OR SUM(単月前年)=0 THEN 0
				ELSE SUM(単月実績)/SUM(単月前年)*100
			END,
			CASE 
				WHEN SUM(単月実績)=0 OR SUM(単月予算)=0 THEN 0
				ELSE SUM(単月実績)/SUM(単月予算)*100
			END,
			SUM(累計前年),
			SUM(累計予算),
			SUM(累計実績),
			CASE 
				WHEN SUM(累計実績)=0 OR SUM(累計前年)=0 THEN 0
				ELSE SUM(累計実績)/SUM(累計前年)*100
			END,
			CASE 
				WHEN SUM(累計実績)=0 OR SUM(累計予算)=0 THEN 0
				ELSE SUM(累計実績)/SUM(累計予算)*100
			END
		FROM WF_損益計算書単月
			WHERE 合計CD=4 AND 科目CD=0 AND 
					SESSIONID=CONVERT(varchar,@varSessionID) AND 
					作成日時=CONVERT(varchar,@varSysDate)
			GROUP BY SESSIONID,作成日時,企業CD,店舗CD,店舗名称

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					営業利益作成			                             		*/
/*------------------------------------------------------------------------*/

	INSERT INTO WF_損益計算書単月

	(SESSIONID,作成日時,企業CD,店舗CD,店舗名称,
			合計CD,合計名称,経費CD,
			集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
			単月前年,単月予算,単月実績,
			単月前年比,単月予算比,
			累計前年,累計予算,累計実績,
			累計前年比,累計予算比)

		SELECT
			売上高.SESSIONID,売上高.作成日時,
			売上高.企業CD,売上高.店舗CD,売上高.店舗名称,
			6,CONVERT(varchar,'営業利益'),0,
			0,null,0,null,0,0,
			売上高.単月前年-売上原価.単月前年-販売管理費.単月前年,
			売上高.単月予算-売上原価.単月予算-販売管理費.単月予算,
			売上高.単月実績-売上原価.単月実績-販売管理費.単月実績,
			CASE
				WHEN (売上高.単月実績-売上原価.単月実績-販売管理費.単月実績=0) OR
					(売上高.単月前年-売上原価.単月前年-販売管理費.単月前年=0) THEN 0
				ELSE (売上高.単月実績-売上原価.単月実績-販売管理費.単月実績)/
					(売上高.単月前年-売上原価.単月前年-販売管理費.単月前年)*100
			END,
			CASE
				WHEN (売上高.単月実績-売上原価.単月実績-販売管理費.単月実績=0) OR
					(売上高.単月予算-売上原価.単月予算-販売管理費.単月予算=0) THEN 0
				ELSE (売上高.単月実績-売上原価.単月実績-販売管理費.単月実績)/
					(売上高.単月予算-売上原価.単月予算-販売管理費.単月予算)*100
			END,

			売上高.累計前年-売上原価.累計前年-販売管理費.累計前年,
			売上高.累計予算-売上原価.累計予算-販売管理費.累計予算,
			売上高.累計実績-売上原価.累計実績-販売管理費.累計実績,
			CASE
				WHEN (売上高.累計実績-売上原価.累計実績-販売管理費.累計実績=0) OR
					(売上高.累計前年-売上原価.累計前年-販売管理費.累計前年=0) THEN 0
				ELSE (売上高.累計実績-売上原価.累計実績-販売管理費.累計実績)/
					(売上高.累計前年-売上原価.累計前年-販売管理費.累計前年)*100
			END,
			CASE
				WHEN (売上高.累計実績-売上原価.累計実績-販売管理費.累計実績=0) OR
					(売上高.累計予算-売上原価.累計予算-販売管理費.累計予算=0) THEN 0
				ELSE (売上高.累計実績-売上原価.累計実績-販売管理費.累計実績)/
					(売上高.累計予算-売上原価.累計予算-販売管理費.累計予算)*100
			END

			FROM (
					(SELECT * FROM WF_損益計算書単月 WHERE 合計CD=1) 売上高 
					INNER JOIN 
					(SELECT * FROM WF_損益計算書単月 WHERE 合計CD=2) 売上原価 ON 
					(売上高.店舗CD = 売上原価.店舗CD) AND 
					(売上高.企業CD = 売上原価.企業CD) AND 
					(売上高.作成日時 = 売上原価.作成日時) AND 
					(売上高.SESSIONID = 売上原価.SESSIONID)) 
				INNER JOIN 
					(SELECT * FROM WF_損益計算書単月 WHERE 合計CD=5) 販売管理費 ON 
					(売上原価.店舗CD = 販売管理費.店舗CD) AND 
					(売上原価.企業CD = 販売管理費.企業CD) AND 
					(売上原価.作成日時 = 販売管理費.作成日時) AND 
					(売上原価.SESSIONID = 販売管理費.SESSIONID)
			WHERE
				売上高.SESSIONID=CONVERT(varchar,@varSessionID) AND 
				売上高.作成日時=CONVERT(varchar,@varSysDate)

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					総合計作成			                             		*/
/*------------------------------------------------------------------------*/

	--選択なしのみ総合計を登録する
	IF @NoSelect = 1
		BEGIN

			INSERT INTO WF_損益計算書単月
		
			(SESSIONID,作成日時,企業CD,店舗CD,店舗名称,
					合計CD,合計名称,経費CD,
					集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
					単月前年,単月予算,単月実績,
					単月前年比,単月予算比,
					累計前年,累計予算,累計実績,
					累計前年比,累計予算比)
		
				SELECT
					SESSIONID,作成日時,企業CD,MAX(店舗CD)+1,'総合計', 
					合計CD,合計名称,経費CD,
					集計科目CD,集計科目名称,科目CD,科目名称,行番号1,行番号2,
					SUM(単月前年),SUM(単月予算),SUM(単月実績),
					CASE
						WHEN (SUM(単月実績)=0 OR SUM(単月前年)=0) THEN 0
						ELSE (SUM(単月実績)/SUM(単月前年))*100
					END,
					CASE
						WHEN (SUM(単月実績)=0 OR SUM(単月予算)=0) THEN 0
						ELSE (SUM(単月実績)/SUM(単月予算))*100
					END,
		
					SUM(累計前年),SUM(累計予算),SUM(累計実績),
					CASE
						WHEN (SUM(累計実績)=0 OR SUM(累計前年)=0) THEN 0
						ELSE (SUM(累計実績)/SUM(累計前年))*100
					END,
					CASE
						WHEN (SUM(累計実績)=0 OR SUM(累計予算)=0) THEN 0
						ELSE (SUM(累計実績)/SUM(累計予算))*100
					END

					FROM WF_損益計算書単月 

					WHERE
						SESSIONID=CONVERT(varchar,@varSessionID) AND 
						作成日時=CONVERT(varchar,@varSysDate)
					
					GROUP BY 
					SESSIONID,作成日時,企業CD,合計CD,合計名称,
					経費CD,集計科目CD,集計科目名称,
					科目CD,科目名称,行番号1,行番号2
		
			IF @@error <> 0 GOTO Error_RollBack

		END

/*------------------------------------------------------------------------*/
/* 						構成比			                              	*/
/*------------------------------------------------------------------------*/

	UPDATE WF_損益計算書単月
	SET 
		単月構成比=
			CASE 
				WHEN ISNULL(WF_損益計算書単月.単月実績,0)=0 OR ISNULL(売上高.単月実績,0)=0 THEN 0
				ELSE ISNULL(WF_損益計算書単月.単月実績,0)/ISNULL(売上高.単月実績,0)*100
			END,
		累計構成比=
			CASE 
				WHEN ISNULL(WF_損益計算書単月.累計実績,0)=0 OR ISNULL(売上高.累計実績,0)=0 THEN 0
				ELSE ISNULL(WF_損益計算書単月.累計実績,0)/ISNULL(売上高.累計実績,0)*100
			END

	FROM WF_損益計算書単月 LEFT JOIN 

	(SELECT * FROM WF_損益計算書単月 WHERE 合計CD=1) 売上高 ON

	(WF_損益計算書単月.店舗CD = 売上高.店舗CD) AND 
	(WF_損益計算書単月.企業CD = 売上高.企業CD) AND 
	(WF_損益計算書単月.作成日時 = 売上高.作成日時) AND 
	(WF_損益計算書単月.SESSIONID = 売上高.SESSIONID)

	WHERE	WF_損益計算書単月.SESSIONID=CONVERT(varchar,@varSessionID) AND 
			WF_損益計算書単月.作成日時=CONVERT(varchar,@varSysDate)

	IF @@error <> 0 GOTO Error_RollBack

/*------------------------------------------------------------------------*/
/* 					最終処理				                              */
/*------------------------------------------------------------------------*/

/* コミット */
	COMMIT TRANSACTION		

/* ワークファイルから値をゲット(データ存在チェックのため) */

	SET @intRecCnt=0

	SELECT @intRecCnt = COUNT(*) FROM WF_損益計算書単月
	WHERE SESSIONID = @varSessionID AND 作成日時 = @varSysDate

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

