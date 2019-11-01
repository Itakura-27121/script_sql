if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PW_CXDｼｽﾃﾑ連携勤怠ﾃﾞｰﾀ取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PW_CXDｼｽﾃﾑ連携勤怠ﾃﾞｰﾀ取得]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PW_CXDｼｽﾃﾑ連携勤怠ﾃﾞｰﾀ取得
	  @intKigyoCd    int
	, @varTargetDate varchar(19)
	, @varCreateDate varchar(19)
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PW_CXDｼｽﾃﾑ連携勤怠ﾃﾞｰﾀ取得
 *	機能概要	: 
 *	引数		: intKigyoCd		: 企業CD
 *				: varTargetDate		: 抽出対象日時
 *				: varCreateDate		: 作成日時
 *	戻値		: 取得データ
 *	備考		: 
 *	更新履歴	: Rev 12.1.20  No.345 CXDネクスト by 吉村
 *	        	: Rev 16.3.29  No.16_004 CXDネクスト連携　勤怠データ受渡しの件 by 力久
 ************************************************************************/

	SELECT
		 RIGHT('0000000' + CAST(ISNULL(企業店舗変換.提供会社コード, 企業のみ変換.提供会社コード) AS VARCHAR), 7) AS 提供会社コード
		,'0002' AS サービスコード
		,RIGHT('000' + CAST(FLOOR(ISNULL(企業店舗変換.企業CD, 企業のみ変換.企業CD) / 10000) AS VARCHAR), 3) AS グループコード
		,RIGHT('0000' + CAST((ISNULL(企業店舗変換.企業CD, 企業のみ変換.企業CD) % 10000) AS VARCHAR), 4) AS 会社コード
		,CAST(ISNULL(企業店舗変換.店舗CD,日別実働時間.店舗CD) AS VARCHAR) AS 店舗コード
		,'02' AS 科目コード
		,REPLACE(日別実働時間.年月日, '/', '') AS 発生日
		,REPLACE(REPLACE(REPLACE(@varCreateDate, '/', ''), ' ', ''), ':', '') AS 作成日時
		,RIGHT('0000000000' + CAST(CAST(ROUND(SUM(日別実働時間.人件費) + SUM(IsNull(勤怠月給人件費.月給人件費,0)), 0) AS NUMERIC) AS VARCHAR), 10) AS 金額
		,'2' AS 税区分
	FROM
		(
		SELECT
			 B_日別実働時間F.企業CD
			,B_日別実働時間F.店舗CD
			,B_日別実働時間F.年月日
			,MAX(B_日別実働時間F.更新日付) AS 更新日付
			,SUM(B_日別実働時間F.人件費) AS 人件費
		FROM
			B_日別実働時間F WITH(NOLOCK)
		GROUP BY
			 B_日別実働時間F.企業CD
			,B_日別実働時間F.店舗CD
			,B_日別実働時間F.年月日
		) AS 日別実働時間
	LEFT JOIN
		M_ｼｽﾃﾑ連携企業変換 AS 企業店舗変換 WITH(NOLOCK)
	ON
		企業店舗変換.ASPIT企業CD = 日別実働時間.企業CD
	AND	企業店舗変換.ASPIT店舗CD = 日別実働時間.店舗CD
	AND	企業店舗変換.POS区分 = 3
	LEFT JOIN
		M_ｼｽﾃﾑ連携企業変換 AS 企業のみ変換 WITH(NOLOCK)
	ON
		企業のみ変換.ASPIT企業CD = 日別実働時間.企業CD
	AND	企業のみ変換.ASPIT店舗CD = 0
	AND	企業のみ変換.POS区分 = 3
	LEFT JOIN
		MNT_ﾃﾞｰﾀ抽出店舗管理 WITH(NOLOCK)
	ON
		MNT_ﾃﾞｰﾀ抽出店舗管理.ﾌﾟﾛｸﾞﾗﾑID = 'TWP220'
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.EXE区分 = 2
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.企業CD = 日別実働時間.企業CD
	AND	MNT_ﾃﾞｰﾀ抽出店舗管理.店舗CD = 日別実働時間.店舗CD
	LEFT JOIN
		(
		SELECT
			 B_勤怠F.企業CD
			,B_勤怠F.店舗CD
			,B_勤怠F.年月日
			,SUM(IsNull(B_勤怠ｻﾌﾞF.月給人件費,0)) AS 月給人件費
		FROM
			B_勤怠F WITH(NOLOCK)
		LEFT JOIN
			B_勤怠ｻﾌﾞF  WITH(NOLOCK)
		ON
			B_勤怠F.企業CD = B_勤怠ｻﾌﾞF.企業CD
		AND B_勤怠F.社員CD = B_勤怠ｻﾌﾞF.社員CD
		AND B_勤怠F.年月日 = B_勤怠ｻﾌﾞF.年月日
		WHERE
			B_勤怠F.企業CD = @intKigyoCd
		AND B_勤怠F.実労働時間 = 0
		GROUP BY
			 B_勤怠F.企業CD
			,B_勤怠F.店舗CD
			,B_勤怠F.年月日
		) AS 勤怠月給人件費
	ON
		勤怠月給人件費.企業CD = 日別実働時間.企業CD
	AND	勤怠月給人件費.店舗CD = 日別実働時間.店舗CD
	AND	勤怠月給人件費.年月日 = 日別実働時間.年月日
	WHERE
		日別実働時間.企業CD = @intKigyoCd
	AND	日別実働時間.更新日付 >= @varTargetDate
	AND 日別実働時間.更新日付 < @varCreateDate
	AND (CASE WHEN EXISTS (SELECT * FROM MNT_ﾃﾞｰﾀ抽出店舗管理 AS 店舗管理 WITH(NOLOCK) WHERE 店舗管理.ﾌﾟﾛｸﾞﾗﾑID = 'TWP220' AND 店舗管理.EXE区分 = 2 AND 店舗管理.企業CD = 日別実働時間.企業CD)
		 THEN (CASE WHEN MNT_ﾃﾞｰﾀ抽出店舗管理.店舗CD IS NULL THEN 0 ELSE 1 END)
		 ELSE 1 END) = 1
	AND (企業店舗変換.企業CD IS NOT NULL OR 企業のみ変換.企業CD IS NOT NULL)
	GROUP BY
		 ISNULL(企業店舗変換.提供会社コード, 企業のみ変換.提供会社コード)
		,ISNULL(企業店舗変換.企業CD, 企業のみ変換.企業CD)
		,ISNULL(企業店舗変換.店舗CD,日別実働時間.店舗CD)
		,日別実働時間.年月日

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
