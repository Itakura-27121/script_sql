if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_CXDｼｽﾃﾑ連携経費ﾃﾞｰﾀ取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_CXDｼｽﾃﾑ連携経費ﾃﾞｰﾀ取得]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PW_CXDｼｽﾃﾑ連携経費ﾃﾞｰﾀ取得
	  @intKigyoCd    int
	, @varTargetDate varchar(19)
	, @varCreateDate varchar(19)
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PW_CXDｼｽﾃﾑ連携経費ﾃﾞｰﾀ取得
 *	機能概要	: 
 *	引数		: intKigyoCd		: 企業CD
 *				: varTargetDate		: 抽出対象日時
 *				: varCreateDate		: 作成日時
 *	戻値		: 取得データ
 *	備考		: 
 *	更新履歴	: Rev 12.1.20  No.345 CXDネクスト by 吉村
 ************************************************************************/

	SELECT
		 RIGHT('0000000' + CAST(ISNULL(企業店舗変換.提供会社コード, 企業のみ変換.提供会社コード) AS VARCHAR), 7) AS 提供会社コード
		,'0001' AS サービスコード
		,RIGHT('000' + CAST(FLOOR(ISNULL(企業店舗変換.企業CD, 企業のみ変換.企業CD) / 10000) AS VARCHAR), 3) AS グループコード
		,RIGHT('0000' + CAST((ISNULL(企業店舗変換.企業CD, 企業のみ変換.企業CD) % 10000) AS VARCHAR), 4) AS 会社コード
		,CAST(ISNULL(企業店舗変換.店舗CD,経費実績.店舗CD) AS VARCHAR) AS 店舗コード
		,'03' AS 科目コード
		,REPLACE(経費実績.年月日, '/', '') AS 発生日
		,REPLACE(REPLACE(REPLACE(@varCreateDate, '/', ''), ' ', ''), ':', '') AS 作成日時
		,RIGHT('0000000000' + CAST(CAST(FLOOR(経費実績.税抜金額) AS NUMERIC) AS VARCHAR), 10) AS 金額
		,'1' AS 税区分
	FROM
		(
		SELECT
			 経費実績.企業CD
			,経費実績.店舗CD
			,経費実績.年月日
			,MAX(経費実績.更新日付) AS 更新日付
			,SUM(経費実績.税抜金額) AS 税抜金額
		FROM
			(
			SELECT
				 F_経費実績F.企業CD
				,F_経費実績F.店舗CD
				,F_経費実績F.年月日
				,F_経費実績F.更新日付
				,F_経費実績F.実績金額 AS 税抜金額
			FROM
				F_経費実績F
			WHERE
				F_経費実績F.企業CD = @intKigyoCd
			) AS 経費実績
		GROUP BY 
			 経費実績.企業CD
			,経費実績.店舗CD
			,経費実績.年月日
		) AS 経費実績
	LEFT JOIN
		M_ｼｽﾃﾑ連携企業変換 AS 企業店舗変換
	ON
		企業店舗変換.ASPIT企業CD = 経費実績.企業CD
	AND	企業店舗変換.ASPIT店舗CD = 経費実績.店舗CD
	AND	企業店舗変換.POS区分 = 3
	LEFT JOIN
		M_ｼｽﾃﾑ連携企業変換 AS 企業のみ変換
	ON
		企業のみ変換.ASPIT企業CD = 経費実績.企業CD
	AND	企業のみ変換.ASPIT店舗CD = 0
	AND	企業のみ変換.POS区分 = 3
	LEFT JOIN
		MNT_ﾃﾞｰﾀ抽出店舗管理
	ON
		MNT_ﾃﾞｰﾀ抽出店舗管理.ﾌﾟﾛｸﾞﾗﾑID = 'TWP220'
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.EXE区分 = 3
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.企業CD = 経費実績.企業CD
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.店舗CD = 経費実績.店舗CD
	WHERE
		経費実績.更新日付 >= @varTargetDate
	AND 経費実績.更新日付 < @varCreateDate
	AND (CASE WHEN EXISTS (SELECT * FROM MNT_ﾃﾞｰﾀ抽出店舗管理 AS 店舗管理 WHERE 店舗管理.ﾌﾟﾛｸﾞﾗﾑID = 'TWP220' AND 店舗管理.EXE区分 = 3 AND 店舗管理.企業CD = 経費実績.企業CD)
		 THEN (CASE WHEN MNT_ﾃﾞｰﾀ抽出店舗管理.店舗CD IS NULL THEN 0 ELSE 1 END)
		 ELSE 1 END) = 1
	AND (企業店舗変換.企業CD IS NOT NULL OR 企業のみ変換.企業CD IS NOT NULL)

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
