CREATE FUNCTION [dbo].[fn_Get第N営業日](
    @numKigyoCode AS NUMERIC(8, 0)
    , @numTenpoCode AS NUMERIC(4, 0)
    , @varBaseDate AS VARCHAR(10)
    , @intDayCount AS INT
)
RETURNS VARCHAR(10)
AS
/************************************************************************
 *  オブジェクト: [fn_Get第N営業日]
 *  機能概要    : M_店休日を基に第N営業日を取得する
 *  引数        : @numKigyoCode : 企業CD
 *              : @numTenpoCode : 店舗CD
 *              : @varBaseDate  : 基点日 (YYYY/MM/DD)
 *              : @intDayCount  : 営業日カウント（第N営業日のNの数値。1～の整数）
 *  戻り値      : 第N営業日
 *  更新履歴    : Rev 24.11.15  V2A9-1052 ASPIT使用状況測定データのダウンロード機能 (s-1331) by 廣瀬
 ************************************************************************/
BEGIN
    DECLARE @varEigyobi varchar(10) --第N営業日

    SELECT @varEigyobi = 営業日一覧.年月日
    FROM ( 
        SELECT
            Z_年月日.年月日
            , ROW_NUMBER() OVER (ORDER BY Z_年月日.年月日) AS 日数カウント 
        FROM Z_年月日 WITH (NOLOCK) 
        WHERE Z_年月日.年月日 >= @varBaseDate
        AND NOT EXISTS ( 
            SELECT * 
            FROM M_店休日 
            WHERE 企業CD = @numKigyoCode
                AND 店舗CD = @numTenpoCode 
                AND Z_年月日.年月日 = M_店休日.年月日
        )
    ) 営業日一覧 
    WHERE 日数カウント = @intDayCount

    RETURN @varEigyobi
END