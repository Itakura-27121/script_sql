SET ANSI_NULLS OFF
GO

SET QUOTED_IDENTIFIER OFF
GO

IF OBJECT_ID('fn_IsHoliday') IS NOT NULL    
  DROP FUNCTION fn_IsHoliday;
GO

/*CREATE FUNCTION …*/
CREATE FUNCTION fn_IsHoliday(
	@varNengetubi varchar(10)
)RETURNS bit
AS
--------------------------------------------------------------------
--  関数名		: fn_IsHoliday
--  機能概要	: 土日祝祭日の判断
--  引数		: @varNengetubi:yyyy/mm/dd
--  戻り値		: 土日祝祭日：1、平日：0
--  備考		: 
--  更新履歴	: Rev 12.04.06 by 田坂
--------------------------------------------------------------------
BEGIN
	declare @bitDoNitiShukujituFLG bit		--土日祝日フラグ

        SET @bitDoNitiShukujituFLG =
        CASE WHEN DATEPART(weekday,@varNengetubi) IN (1,7) THEN
			--土日
            1
        ELSE
			--平日
            0
        END

		IF @bitDoNitiShukujituFLG = 0
			--平日の場合は祝祭日マスタを確認
			IF (SELECT 1 FROM M_祝祭日 WHERE 年月日 = @varNengetubi) = 1
			    SET @bitDoNitiShukujituFLG = 1
		
	RETURN @bitDoNitiShukujituFLG
END


GO

