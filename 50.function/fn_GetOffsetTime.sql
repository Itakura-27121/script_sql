SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

DROP FUNCTION fn_GetOffsetTime
GO

/*CREATE FUNCTION */
CREATE  FUNCTION dbo.fn_GetOffsetTime(
	 @strInputTime		varchar(5)
	,@intOffsetHour		int
	,@intOffsetMinute	int
)
RETURNS varchar(7)
AS
/************************************************************************
 *	オブジェクト: ユーザー定義関数
 *	関数名		: dbo.fn_GetOffsetTime
 *	機能概要	: 時刻文字列(HH:mm)をオフセットした時刻文字列を取得する。
 *	引数		: strInputTime		: 時刻文字列(HH:mm)
 *				: intOffsetHour		: オフセット時間
 *				: intOffsetMinute	: オフセット分
 *	戻値		: オフセット済時刻文字列(HH:mm)
 *	備考		: 
 *	更新履歴	: Rev 14.5.29 新規作成 by 吉村
 ************************************************************************/
BEGIN
	DECLARE @strResult varchar(5)
	SET @strResult = @strInputTime
	If LEN(@strInputTime) = 5
	BEGIN
		SET @strResult = (SUBSTRING(CONVERT(VARCHAR, DATEADD(minute, @intOffsetMinute, DATEADD(hour, @intOffsetHour, '2000/01/01 ' + @strInputTime)), 120), 12, 5))
	END
	RETURN (@strResult)
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

