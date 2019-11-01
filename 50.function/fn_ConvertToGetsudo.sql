SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_ConvertToGetsudo
GO

/*CREATE FUNCTION */
CREATE  FUNCTION dbo.fn_ConvertToGetsudo(
	 @strInputDate		varchar(10)
	,@intKessanTsuki	int
	,@intKessanbi		int
	,@intNendoFlg		int
	,@intGetsudoFlg		int
	,@intFlg			int
)
RETURNS varchar(7)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_ConvertToGetsudo
 *	機能概要	: 日付文字列から月度7桁文字列を返却する。
 *				: 日付10桁→対応する月度7桁
 *				: 月度7桁→入力をそのまま返却
 *				: 年4桁→年度開始月or年度末月
 *	引数		: strInputDate		: 入力日付文字列
 *				: intKessanTsuki	: 決算月(企業マスタ)
 *				: intKessanbi		: 決算日(企業マスタ)
 *				: intNendoFlg		: 年度フラグ(企業マスタ)
 *				: intGetsudoFlg		: 月度フラグ(企業マスタ)
 *				: intFlg			: 0:開始、1:終了(入力が年の場合に有効)
 *	戻値		: 年度4桁文字列
 *	備考		: 
 *	更新履歴	: Rev 11.07.22 新規作成 by 吉村
 ************************************************************************/
BEGIN
	DECLARE @strTmpY			varchar(4)
	DECLARE @strTmpM			varchar(2)
	DECLARE @strTmpD			varchar(2)
	DECLARE @strTmpDate			varchar(10)
	DECLARE @strResult			varchar(7)
	
	------------------------------------------------------
	-- 入力日付文字列長で場合分け
	------------------------------------------------------
	If LEN(@strInputDate) = 10
	BEGIN
		--日⇒年月に変換
		SET @strResult = dbo.fn_GetGetsudo(@strInputDate,@intKessanbi,@intGetsudoFlg)
	END
	Else If LEN(@strInputDate) >= 7
	BEGIN
		--年月
		SET @strResult = LEFT(@strInputDate, 7)
	END
	Else If LEN(@strInputDate) >= 4
	BEGIN
		--年度⇒日⇒年月に変換
		--年度開始日 or 年度終了日
		IF @intFlg = 0
			SET @strTmpDate = LEFT(dbo.fn_GetNendoHanni2(LEFT(@strInputDate,4),@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg), 10)
		ELSE
			SET @strTmpDate = RIGHT(dbo.fn_GetNendoHanni2(LEFT(@strInputDate,4),@intKessanTsuki,@intKessanbi,@intNendoFlg,@intGetsudoFlg), 10)
		
		--年月に変換
		SET @strResult = dbo.fn_GetGetsudo(@strTmpDate,@intKessanbi,@intGetsudoFlg)
	END
	RETURN (@strResult)
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

