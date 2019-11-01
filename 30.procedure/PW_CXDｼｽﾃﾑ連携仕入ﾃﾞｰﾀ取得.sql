if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_CXDｼｽﾃﾑ連携仕入ﾃﾞｰﾀ取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_CXDｼｽﾃﾑ連携仕入ﾃﾞｰﾀ取得]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PW_CXDｼｽﾃﾑ連携仕入ﾃﾞｰﾀ取得
	  @intKigyoCd    int
	, @varTargetDate varchar(19)
	, @varCreateDate varchar(19)
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PW_CXDｼｽﾃﾑ連携仕入ﾃﾞｰﾀ取得
 *	機能概要	: 
 *	引数		: intKigyoCd		: 企業CD
 *				: varTargetDate		: 抽出対象日時
 *				: varCreateDate		: 作成日時
 *	戻値		: 取得データ
 *	備考		: 
 *	更新履歴	: Rev 12.1.20  No.345 CXDネクスト by 吉村
 *				: Rev 18.11.8  【保守対応】タイムアウト対応 by tamura
 ************************************************************************/

	SELECT
		 RIGHT('0000000' + CAST(ISNULL(企業店舗変換.提供会社コード, 企業のみ変換.提供会社コード) AS VARCHAR), 7) AS 提供会社コード
		,'0001' AS サービスコード
		,RIGHT('000' + CAST(FLOOR(ISNULL(企業店舗変換.企業CD, 企業のみ変換.企業CD) / 10000) AS VARCHAR), 3) AS グループコード
		,RIGHT('0000' + CAST((ISNULL(企業店舗変換.企業CD, 企業のみ変換.企業CD) % 10000) AS VARCHAR), 4) AS 会社コード
		,CAST(ISNULL(企業店舗変換.店舗CD,仕入伝票.店舗CD) AS VARCHAR) AS 店舗コード
		,'01' AS 科目コード
		,REPLACE(仕入伝票.精算仕入日, '/', '') AS 発生日
		,REPLACE(REPLACE(REPLACE(@varCreateDate, '/', ''), ' ', ''), ':', '') AS 作成日時
		,CASE WHEN 仕入伝票.税抜金額 >= 0
		 THEN RIGHT('0000000000' + CAST(CAST(FLOOR(仕入伝票.税抜金額) AS NUMERIC) AS VARCHAR), 10)
		 ELSE '-' + RIGHT('0000000000' + CAST(CAST(FLOOR(- 仕入伝票.税抜金額) AS NUMERIC) AS VARCHAR), 9)
		 END AS 金額
		,'2' AS 税区分
	FROM
		(
		SELECT
			 仕入伝票.企業CD
			,仕入伝票.店舗CD
			,仕入伝票.精算仕入日
			,MAX(仕入伝票.更新日付) AS 更新日付
			,SUM(ISNULL(仕入伝票.税抜金額,0)) AS 税抜金額
		FROM
			(
			SELECT
				 S_仕入伝票HF.企業CD
				,S_仕入伝票HF.店舗CD
				,S_仕入伝票HF.精算仕入日
				,S_仕入日次実績F.更新日付
				,dbo.fn_CalculateZeinuki(
				   S_仕入伝票MF.店舗仕入金額
				 , S_仕入伝票HF.伝票区分
				 , M_業者企業食材.消費税区分
				 , (SELECT CASE WHEN S_仕入伝票HF.精算仕入日 < 旧消費税開始日 THEN 0 ELSE (CASE WHEN S_仕入伝票HF.精算仕入日 < 新消費税開始日 THEN 旧消費税率 ELSE 新消費税率 END) END FROM M_ｺﾝﾄﾛｰﾙ WHERE ID = 1)
				 , IsNull(M_企業仕入先.消費税端数処理区分, M_仕入先.消費税端数処理区分)) 税抜金額
			FROM
				S_仕入伝票HF
			INNER JOIN
				S_仕入伝票MF
			ON
				S_仕入伝票MF.企業CD = S_仕入伝票HF.企業CD
			AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
			INNER JOIN
				S_仕入日次実績F
			ON
				S_仕入日次実績F.企業CD = S_仕入伝票HF.企業CD
			AND S_仕入日次実績F.店舗CD = S_仕入伝票HF.店舗CD
			AND S_仕入日次実績F.部門CD = S_仕入伝票HF.部門CD
			AND S_仕入日次実績F.仕入日 = S_仕入伝票HF.精算仕入日
			AND S_仕入日次実績F.仕入先CD = S_仕入伝票HF.仕入先CD
			AND S_仕入日次実績F.企業食材CD = S_仕入伝票MF.企業食材CD
			LEFT JOIN
				M_仕入先 WITH(NOLOCK)
			ON
				M_仕入先.仕入先CD = S_仕入伝票HF.仕入先CD
			LEFT JOIN
				M_企業仕入先 WITH(NOLOCK)
			ON
				M_企業仕入先.企業CD = S_仕入伝票HF.企業CD
			AND	M_企業仕入先.仕入先CD = M_仕入先.仕入先CD
			LEFT JOIN
				M_業者企業食材 WITH(NOLOCK)
			ON
				M_業者企業食材.企業CD = S_仕入伝票HF.企業CD
			AND	M_業者企業食材.業者CD = S_仕入伝票HF.仕入先CD
			AND	M_業者企業食材.業者食材CD = S_仕入伝票MF.業者食材CD
			WHERE
				S_仕入伝票HF.企業CD = @intKigyoCd
			AND	S_仕入日次実績F.更新日付 >= @varTargetDate
			AND S_仕入日次実績F.更新日付 < @varCreateDate
			) AS 仕入伝票
		GROUP BY 
			 仕入伝票.企業CD
			,仕入伝票.店舗CD
			,仕入伝票.精算仕入日
		) AS 仕入伝票
	LEFT JOIN
		M_ｼｽﾃﾑ連携企業変換 AS 企業店舗変換 WITH(NOLOCK)
	ON
		企業店舗変換.ASPIT企業CD = 仕入伝票.企業CD
	AND	企業店舗変換.ASPIT店舗CD = 仕入伝票.店舗CD
	AND	企業店舗変換.POS区分 = 3
	LEFT JOIN
		M_ｼｽﾃﾑ連携企業変換 AS 企業のみ変換 WITH(NOLOCK)
	ON
		企業のみ変換.ASPIT企業CD = 仕入伝票.企業CD
	AND	企業のみ変換.ASPIT店舗CD = 0
	AND	企業のみ変換.POS区分 = 3
	LEFT JOIN
		MNT_ﾃﾞｰﾀ抽出店舗管理 WITH(NOLOCK)
	ON
		MNT_ﾃﾞｰﾀ抽出店舗管理.ﾌﾟﾛｸﾞﾗﾑID = 'TWP220'
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.EXE区分 = 1
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.企業CD = 仕入伝票.企業CD
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.店舗CD = 仕入伝票.店舗CD
	WHERE
		 (CASE WHEN EXISTS (SELECT * FROM MNT_ﾃﾞｰﾀ抽出店舗管理 AS 店舗管理 WITH(NOLOCK) WHERE 店舗管理.ﾌﾟﾛｸﾞﾗﾑID = 'TWP220' AND 店舗管理.EXE区分 = 1 AND 店舗管理.企業CD = 仕入伝票.企業CD)
		 THEN (CASE WHEN MNT_ﾃﾞｰﾀ抽出店舗管理.店舗CD IS NULL THEN 0 ELSE 1 END)
		 ELSE 1 END) = 1
	AND (企業店舗変換.企業CD IS NOT NULL OR 企業のみ変換.企業CD IS NOT NULL)

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
