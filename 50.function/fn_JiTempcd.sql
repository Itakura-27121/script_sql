SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_JiTempcd
GO

CREATE  FUNCTION dbo.fn_JiTempcd(
	@pKigyocd numeric(8,0),@pSyaincd  numeric(8,0),@pDate nvarchar(10))
returns numeric(8,0)
as
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: dbo.fn_JiTempcd
//  版数		: 001
//  機能概要		: 社員が所属する店舗CD(自店舗)を取得する
//  引数		: @pKigyocd:企業CD,@pSyaincd:社員CD,@pDate:対象年月日
//  戻り値		: 自店舗CD
//  備考		: 入社していない者又は退職者は0を戻り値とする
//  更新履歴	: 2002/01/18 Rev1.0.0  by 西村
//  更新履歴	: 2005/04/27 Rev5.4.27 by 西村 入社日、退社日の条件を削除
/⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
	declare @JiTempcd numeric(8,0)
	SET @JiTempcd = 0

	SELECT @JiTempcd = 
		/*CASE WHEN (退社年月日 IS NULL 
				OR 退社年月日 = '9999/99/99' OR 退社年月日 >= @pDate)
				AND 入社年月日 <= @pDate
			   THEN 
		*/
				CASE WHEN M_社員.新店舗開始日 IS NULL 
					OR M_社員.新店舗開始日 = '9999/99/99' 
					OR M_社員.新店舗開始日 > @pDate
		   		THEN M_社員.店舗CD 
				ELSE M_社員.新店舗CD END 
		/*
			   ELSE 0 END
		*/
		FROM M_社員
	WHERE 企業CD = @pKigyocd AND 社員CD = @pSyaincd
	
	RETURN @JiTempcd

END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

