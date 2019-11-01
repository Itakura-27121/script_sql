SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
DROP PROCEDURE PS_支払予定日登録
GO
CREATE  PROCEDURE [dbo].[PS_支払予定日登録]
	--仕様変更に伴い変更 15.07.10 豊永
	-- @varSESSIONID			varchar(20)
	--,@varCreateDateTime		varchar(19)
	--,@varTargetKikanFrom	varchar(10)
	 @varTargetKikanFrom	varchar(10)
	,@varTargetKikanTo		varchar(10)
AS
--------------------------------------------------------------------
--  関数名		: PS_支払予定日登録
--  機能概要	: WS_支払予定日に登録する
--  引数		: @varSESSIONID      :セッション
--  引数		: @varCreateDateTime :作成時間
--  引数		: @varTargetKikanFrom:対象期間From
--  引数		: @varTargetKikanTo  :対象期間To
--  備考		: 
--  更新履歴	: Rev 12.04.06 by 田坂
--              : Rec 15.07.10 by 豊永
--------------------------------------------------------------------
BEGIN
	SET NOCOUNT ON;

    --変数の宣言
    DECLARE @KigyouCD       int
    DECLARE @SiiresakiCD    int
    DECLARE @Gatudo         varchar(7)
    DECLARE @SiharaiYoteibi varchar(10)
    DECLARE @SiharaiKbn     tinyint
    
    --カーソルの宣言
    DECLARE csrWS_支払予定日 CURSOR FOR
		SELECT DISTINCT
			S_仕入伝票HF.企業CD
			, S_仕入伝票HF.仕入先CD
			, S_仕入伝票HF_TEMP.月度
			, CASE
				WHEN M_企業仕入先.支払日 = 99
				THEN CONVERT(CHAR,DATEADD(DAY,-1,DATENAME(YEAR,DATEADD(MONTH,+1,S_仕入伝票HF_TEMP.支払予定日)) + '/' + DATENAME(MONTH,DATEADD(MONTH,+1,S_仕入伝票HF_TEMP.支払予定日)) + '/' + '01'),111)
                ELSE S_仕入伝票HF_TEMP.支払予定日
              END AS 支払予定日
            ,M_企業仕入先.支払区分
        FROM
            S_仕入伝票HF 
            --仕様変更に伴い割愛 15.07.10 豊永
            --INNER JOIN WS_会計連携DL対象FC企業 
            --    ON S_仕入伝票HF.企業CD = WS_会計連携DL対象FC企業.選択企業CD 
            --    AND S_仕入伝票HF.店舗CD = WS_会計連携DL対象FC企業.選択店舗CD 
            --    AND WS_会計連携DL対象FC企業.SESSIONID = @varSESSIONID
            --    AND WS_会計連携DL対象FC企業.作成日時 = @varCreateDateTime
            --INNER JOIN WS_会計連携DL対象仕入先 
            --    ON S_仕入伝票HF.仕入先CD = WS_会計連携DL対象仕入先.選択仕入先CD 
            --    AND WS_会計連携DL対象仕入先.SESSIONID = @varSESSIONID
            --    AND WS_会計連携DL対象仕入先.作成日時 = @varCreateDateTime
            INNER JOIN M_企業仕入先 
                ON S_仕入伝票HF.企業CD = M_企業仕入先.企業CD 
                AND S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD 
            INNER JOIN 
                    (SELECT
                         S_仕入伝票HF.企業CD
                         ,S_仕入伝票HF.企業伝票番号
                        , LEFT(
                            CONVERT(CHAR,
                                DATEADD(MONTH,  
                                    CASE WHEN RIGHT (S_仕入伝票HF.精算仕入日, 2) <= M_企業仕入先.締日 
                                    THEN 0 
                                    ELSE 1 
                                    END
                                , S_仕入伝票HF.精算仕入日
                                )
                            ,111)
                          ,7) AS 月度
                        , LEFT(
                            CONVERT(CHAR,
                                DATEADD(MONTH, M_企業仕入先.支払ｻｲﾄ + 
                                    CASE WHEN RIGHT (S_仕入伝票HF.精算仕入日, 2) <= M_企業仕入先.締日 
                                    THEN 0 
                                    ELSE 1 
                                    END
                                , S_仕入伝票HF.精算仕入日
                                )
                            ,111)
                          ,8) +
                          CASE WHEN M_企業仕入先.支払日 = 99 THEN '01' ELSE STR(M_企業仕入先.支払日,2) END
                          AS 支払予定日
                     FROM
                        S_仕入伝票HF
                        LEFT JOIN M_企業仕入先 
                            ON S_仕入伝票HF.企業CD = M_企業仕入先.企業CD 
                            AND S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD 
                    ) AS S_仕入伝票HF_TEMP
                ON S_仕入伝票HF.企業CD = S_仕入伝票HF_TEMP.企業CD 
                AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票HF_TEMP.企業伝票番号 
        WHERE
            S_仕入伝票HF.精算仕入日 >= @varTargetKikanFrom
            AND S_仕入伝票HF.精算仕入日 <= @varTargetKikanTo

    --カーソルを開く
    OPEN csrWS_支払予定日

    --FETCH（行の取り出し）
    FETCH NEXT FROM csrWS_支払予定日 INTO
    @KigyouCD
    ,@SiiresakiCD
    ,@Gatudo
    ,@SiharaiYoteibi
    ,@SiharaiKbn
    --LOOP
    
    WHILE (@@fetch_status = 0)
    BEGIN
        
        --キー項目単位で削除
        DELETE FROM WS_支払予定日 WHERE 企業CD = @KigyouCD AND 仕入先CD = @SiiresakiCD AND 月度 = @Gatudo
    
        --WS_支払予定日に支払区分を反映後、登録
        INSERT INTO WS_支払予定日 VALUES(
			--仕様変更に伴い変更 15.07.10 豊永
            --@varSESSIONID
            --,@varCreateDateTime
            --,@KigyouCD
             @KigyouCD
            ,@SiiresakiCD
            ,@Gatudo
            ,dbo.fn_ReflectShiharaiKubun(@SiharaiYoteibi,@SiharaiKbn)
        )

        --FETCH（行の取り出し）
        FETCH NEXT FROM csrWS_支払予定日 INTO
        @KigyouCD
        ,@SiiresakiCD
        ,@Gatudo
        ,@SiharaiYoteibi
		,@SiharaiKbn
    end
    
    --カーソルを閉じる
    CLOSE csrWS_支払予定日
    
    --カーソル参照を削除
    DEALLOCATE csrWS_支払予定日

    END
GO
