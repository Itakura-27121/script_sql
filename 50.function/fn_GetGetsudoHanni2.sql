if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetGetsudoHanni2]') and OBJECTPROPERTY(id, N'IsTableFunction') = 1)
DROP FUNCTION fn_GetGetsudoHanni2
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetGetsudoHanni2(
     @vcrGetsudo varchar(7)
    ,@intKessanbi int
    ,@intGetsudoFlg int
)
RETURNS varchar(20)

AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名　 : fn_GetGetsudoHanni2
//  版数　　 : 001
//  機能概要 : 対象月度の日付範囲を取得
//  引数　　 : @vcrGetsudo varchar(7)  : 月度
//  　　　　 : @intKessanbi int        : 決算日
//  　　　　 : @intGetsudoFlg int      : 月度ﾌﾗｸﾞ
//  戻り値　 : 開始日+終了日 varchar(20)
//  備考　　 :
//  更新履歴 : 2005/03/22 Rev 1.0.0 by nishimura
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/
BEGIN
    DECLARE @vcrGetsudoKaishi varchar(10)     --開始日
    DECLARE @vcrGetsudoSyuuryou varchar(10)   --終了日
    DECLARE @vcrGetsudoHani varchar(20)       --開始終了日
    
    IF @intKessanbi = 99
    --月末
    BEGIN
        SET @vcrGetsudoKaishi = @vcrGetsudo + '/01'
        SET @vcrGetsudoSyuuryou = REPLACE(CONVERT(varchar(10),DATEADD(d,-1,DATEADD(m,1,
            CONVERT(datetime,@vcrGetsudoKaishi))),120),'-','/')
    END
    ELSE
    --その他
    BEGIN
        IF @intGetsudoFlg = 0
        BEGIN
            SET @vcrGetsudoKaishi = REPLACE(CONVERT(varchar(10),DateAdd(d,1,CONVERT(datetime,
                @vcrGetsudo + '/'+ CONVERT(varchar(2),@intKessanbi))),120),'-','/')
            SET @vcrGetsudoSyuuryou = REPLACE(CONVERT(varchar(10),DateAdd(m,1,CONVERT(datetime,
                @vcrGetsudo + '/' + CONVERT(varchar(2),@intKessanbi))),120),'-','/')
        END
        ELSE
        BEGIN
            SET @vcrGetsudoKaishi = REPLACE(CONVERT(varchar(10),DateAdd(m,-1,DateAdd(d,1,
                CONVERT(datetime,@vcrGetsudo + '/'+ CONVERT(varchar(2),@intKessanbi)))),120),'-','/')
            SET @vcrGetsudoSyuuryou = @vcrGetsudo + '/' + RIGHT('0' + CONVERT(varchar(2)
                ,@intKessanbi),2)
        END
    END
    
    SET @vcrGetsudoHani = @vcrGetsudoKaishi+@vcrGetsudoSyuuryou
    
    RETURN @vcrGetsudoHani

END