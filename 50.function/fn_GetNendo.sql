if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetNendo]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetNendo
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetNendo(
     @vcrGetsudo varchar(10)
    ,@intKessanTsuki int
    ,@intKessanbi int
    ,@intNendoFlg int
    ,@intGetsudoFlg int
)
RETURNS int

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　: fn_GetNendo
//  版数　　: 001
//  機能概要: 年度を返す
//  引数　　: @vcrDate varchar(10)   :対象月度(yyyy/mm)
//  　　　　: @intKessanTsuki int    :決算月
//  　　　　: @intKessanbi int       :決算日
//  　　　　: @intNendoFlg int       :年度ﾌﾗｸﾞ
//  　　　　: @intGetsudoFlg int     :月度ﾌﾗｸﾞ
//  戻り値　: 年度 int
//  備考　　:
//  更新履歴: 2002/03/15 Rev 1.0.0 by 田代
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @intKessanGetsudo int
    DECLARE @intNendo int    --年度

    IF @intKessanbi = 99
    --決算日が月末
        SET @intKessanGetsudo = @intKessanTsuki
    ELSE
    --それ以外
        IF @intGetsudoFlg = 0
        --月度=開始月
            IF @intKessanGetsudo = 1
                SET @intKessanGetsudo = 12
            ELSE
                SET @intKessanGetsudo = @intKessanTsuki - 1
        ELSE
        --月度=終了月
            SET @intKessanGetsudo = @intKessanTsuki

	IF @intKessanTsuki = 12
		SET @intNendo = DATEPART(yyyy,@vcrGetsudo + '/01')
	ELSE
		IF DATEPART(m,@vcrGetsudo + '/01') > @intKessanGetsudo
			SET @intNendo = DATEPART(yyyy,Dateadd(yyyy,@intNendoFlg,@vcrGetsudo + '/01'))
		ELSE
			SET @intNendo = DATEPART(yyyy,Dateadd(yyyy,-1,Dateadd(yyyy,@intNendoFlg
                ,@vcrGetsudo + '/01')))

    RETURN @intNendo

END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

