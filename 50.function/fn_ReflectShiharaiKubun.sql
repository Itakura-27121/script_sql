SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

IF OBJECT_ID('fn_ReflectShiharaiKubun') IS NOT NULL    
  DROP FUNCTION fn_ReflectShiharaiKubun;
GO

/*CREATE FUNCTION c*/
CREATE FUNCTION [dbo].[fn_ReflectShiharaiKubun](
	@varSiharaiYoteibi varchar(10)
	,@sintShiharaiKubun tinyint
)RETURNS varchar(10)
AS
--------------------------------------------------------------------
--  ŠÖ”–¼		: fn_ReflectShiharaiKubun
--  ‹@”\ŠT—v	: x•¥—\’è“ú‚Éx•¥‹æ•ª‚ğ”½‰f‚·‚é
--  ˆø”		: @varSiharaiYoteibi:x•¥—\’è“ú
--  ˆø”		: @sintShiharaiKubun:x•¥‹æ•ª
--  –ß‚è’l		: x•¥‹æ•ª”½‰fÏ‚İx•¥—\’è“ú
--  ”õl		: x•¥‹æ•ªF0:“y“újÕ“úl—¶‚µ‚È‚¢A1:“y“újÕ“ú‘OA2:“y“újÕ“ú–¾‚¯
--  XV—š—ğ	: Rev 12.04.06 by “câ
--------------------------------------------------------------------
BEGIN
	declare @retSiharaiYoteibi varchar(10)	--–ß‚è’l—p
	declare @bitDoNitiShukujituFLG bit		--“y“új“úƒtƒ‰ƒO

    SET @retSiharaiYoteibi = @varSiharaiYoteibi

	IF @sintShiharaiKubun <> 0
		--“y“újÕ“úl—¶‚·‚éê‡
		WHILE (SELECT dbo.fn_IsHoliday(@retSiharaiYoteibi)) = 1
			SET @retSiharaiYoteibi =
			CASE WHEN @sintShiharaiKubun = 1 THEN
				--“y“újÕ“ú‘O‚Ìê‡A1“ú‘O‚Ö
				CONVERT(CHAR,DATEADD(DAY,-1,@retSiharaiYoteibi),111)
			ELSE
				--“y“újÕ“ú–¾‚¯‚Ìê‡A1“úŒã‚Ö
				CONVERT(CHAR,DATEADD(DAY,1,@retSiharaiYoteibi),111)
			END
	RETURN @retSiharaiYoteibi
END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

