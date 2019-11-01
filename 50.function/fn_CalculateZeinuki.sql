if exists (select * from dbo.sysobjects where id = object_id(N'[fn_CalculateZeinuki]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_CalculateZeinuki
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_CalculateZeinuki(
	  @monKingaku		MONEY
	, @numDenpyoKubun	NUMERIC(1, 0)
	, @numZeiKubun		NUMERIC(1, 0)
	, @monZeiRate		MONEY
	, @numShoriKubun	NUMERIC(1, 0)
)
RETURNS MONEY
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_CalculateZeinuki
 *	機能概要	: 税抜金額を算出して返却する
 *	引数		: monKingaku		: 税抜前金額
 *				: numDenpyoKubun	: 伝票区分(0:仕入 1:返品 2:消費税調整)
 *				: numZeiKubun		: 消費税区分(0:外税 1:内税 2:非課税)
 *				: monZeiRate		: 消費税率
 *				: numShoriKubun		: 消費税端数処理区分(0:切捨て 1:四捨五入 2:切上げ)
 *	戻値		: 税抜金額
 *	備考		: 
 *	更新履歴	: Rev 12.1.26 No.345 CXDネクスト by 吉村
 ************************************************************************/
BEGIN
	IF @numZeiKubun <> 1
		IF @numDenpyoKubun = 1
			RETURN 0 - @monKingaku
		ELSE
			RETURN @monKingaku
	
	IF @monZeiRate = -100
		RETURN NULL
	
	IF @numDenpyoKubun = 1
	BEGIN
		IF @numShoriKubun = 0
			RETURN ROUND((@monKingaku * @monZeiRate/(100+@monZeiRate)) - 0.49,0) - @monKingaku
		Else
			IF @numShoriKubun = 2
				RETURN ROUND((@monKingaku * @monZeiRate/(100+@monZeiRate)) + 0.49, 0) - @monKingaku
		
		RETURN ROUND((@monKingaku * @monZeiRate/(100+@monZeiRate)), 0) - @monKingaku
	END

	IF @numShoriKubun = 0
		RETURN @monKingaku - ROUND((@monKingaku * @monZeiRate/(100+@monZeiRate)) - 0.49,0)
	Else
		IF @numShoriKubun = 2
			RETURN @monKingaku - ROUND((@monKingaku * @monZeiRate/(100+@monZeiRate)) + 0.49, 0)
	
	RETURN @monKingaku - ROUND((@monKingaku * @monZeiRate/(100+@monZeiRate)), 0)
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

/*
テスト用
SELECT
	 dbo.fn_CalculateZeinuki(12966, 0, 1, 5, 0) AS [fn(12966,0,1,5,0)=12349・切捨]
	,dbo.fn_CalculateZeinuki(12966, 0, 1, 5, 1) AS [fn(12966,0,1,5,1)=12349・四五]
	,dbo.fn_CalculateZeinuki(12966, 0, 1, 5, 2) AS [fn(12966,0,1,5,2)=12348・切上]
	,dbo.fn_CalculateZeinuki(12968, 0, 1, 5, 0) AS [fn(12968,0,1,5,0)=12351・切捨]
	,dbo.fn_CalculateZeinuki(12968, 0, 1, 5, 1) AS [fn(12968,0,1,5,1)=12350・四五]
	,dbo.fn_CalculateZeinuki(12968, 0, 1, 5, 2) AS [fn(12968,0,1,5,2)=12350・切上]
	,dbo.fn_CalculateZeinuki(12966, 1, 1, 5, 0) AS [fn(12966,1,1,5,0)=-12349・返品・切捨]
	,dbo.fn_CalculateZeinuki(12966, 1, 1, 5, 1) AS [fn(12966,1,1,5,1)=-12349・返品・四五]
	,dbo.fn_CalculateZeinuki(12966, 1, 1, 5, 2) AS [fn(12966,1,1,5,2)=-12348・返品・切上]
	,dbo.fn_CalculateZeinuki(12968, 1, 1, 5, 0) AS [fn(12968,1,1,5,0)=-12351・返品・切捨]
	,dbo.fn_CalculateZeinuki(12968, 1, 1, 5, 1) AS [fn(12968,1,1,5,1)=-12350・返品・四五]
	,dbo.fn_CalculateZeinuki(12968, 1, 1, 5, 2) AS [fn(12968,1,1,5,2)=-12350・返品・切上]
	,dbo.fn_CalculateZeinuki(12966, 0, 0, 5, 1) AS [fn(12966,0,0,5,1)=12966・外税]
	,dbo.fn_CalculateZeinuki(12968, 1, 0, 5, 2) AS [fn(12966,1,0,5,1)=-12966・返品・外税]
	,dbo.fn_CalculateZeinuki(NULL, 0, 1, 5, 2) AS [fn(NULL,0,1,5,2)=NULL・金額不正]
	,dbo.fn_CalculateZeinuki(12966, NULL, 1, 5, 1) AS [fn(12966,NULL,1,5,2)=12349・伝票区分不正]
	,dbo.fn_CalculateZeinuki(12966, 0, NULL, 5, 1) AS [fn(12966,0,NULL,5,2)=12966・税区分不正]
	,dbo.fn_CalculateZeinuki(12966, 0, 1, NULL, 1) AS [fn(12966,0,1,NULL,2)=NULL・税率不正]
	,dbo.fn_CalculateZeinuki(12966, 0, 1, -100, 1) AS [fn(12966,0,1,-100,2)=NULL・税率不正]
	,dbo.fn_CalculateZeinuki(12966, 0, 1, 5, NULL) AS [fn(12966,0,1,5,NULL)=12349・端数区分不正]
*/