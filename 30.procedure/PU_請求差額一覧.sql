if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PU_請求差額一覧]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PU_請求差額一覧]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

CREATE  PROCEDURE  PU_請求差額一覧
    @numShiireCD    NUMERIC(8,0),   -- 仕入先CD
    @varSessionID   VARCHAR(20),    -- ｾｯｼｮﾝID
    @varSysDate     VARCHAR(19),    -- 作成日時
    @intMeisaiFlg   INT,            -- 明細フラグ(0:無し、1:有り)
    @varKigyoData   VARCHAR(800),   -- 企業データ
    @intKigyoCnt    INT,            -- 企業件数
    @varDateF       VARCHAR(10),    -- 対象日FROM
    @varDateT       VARCHAR(10)     -- 対象日TO
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名  : PU_請求差額一覧
//  版数    : 001
//  機能概要: 仕入伝票から帳票用ワークにデータを抽出
//  引数    : @numShiireCD      仕入先CD
//            @varSessionID     ｾｯｼｮﾝID
//            @varSysDate       作成日時
//            @intMeisaiFlg     明細ﾌﾗｸﾞ(0:無し、1:有り)
//            @varKigyoData     企業ﾃﾞｰﾀ
//            @intKigyoCnt      企業件数
//            @varDateF         対象日ROM
//            @varDateT         対象日TO
//  戻り値  : 
//  備考    : 
//  更新履歴: 2002/12/09  Rev 1.0.0 初版 by 不老
//  更新履歴: 2004/04/09　Rev 4.4.9 FC買掛締対応(差額伝票考慮)  by 山村
//  更新履歴: 2006/04/21　Rev 6.4.21 同一精算日に同一金額がある場合のバグ修正  by 山村
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET  NoCount  ON

-- 変数定義
DECLARE  @intIdx        INT             -- カウンタ
DECLARE  @intStart      INT             -- スタート位置
DECLARE  @numKigyoCD    NUMERIC(8,0)    -- 企業CD

-- 企業指定なしの場合
IF  @varKigyoData  =  '0'

    -- 明細なしの場合、店舗毎集計登録
    IF  @intMeisaiFlg  =  0
        INSERT  INTO  WU_請求差額一覧( 
            SESSIONID, 作成日時, 
            企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
            売上日, 出荷日, 伝票番号, 企業伝票番号, 
            FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
            (SELECT
                @varSessionID, @varSysDate,
                S_仕入伝票HF.企業CD, M_企業.企業略称, M_店舗.FCオーナー企業CD, M_FCオーナー企業.企業略称, S_仕入伝票HF.店舗CD, M_店舗.店舗名称, 
                '0000/00/00', '0000/00/00', 0, 0,
                SUM(店舗伝票合計金額), SUM(伝票合計金額), SUM(店舗伝票外税消費税金額), SUM(伝票外税消費税金額) 
            FROM
                (SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,CASE WHEN 伝票区分 =1 THEN -店舗伝票合計金額 ELSE 店舗伝票合計金額 END 店舗伝票合計金額
						,CASE WHEN 伝票区分 =1 THEN -伝票合計金額 ELSE 伝票合計金額 END 伝票合計金額
						,CASE WHEN 伝票区分 =1 THEN -店舗伝票外税消費税金額 ELSE 店舗伝票外税消費税金額 END 店舗伝票外税消費税金額
						,CASE WHEN 伝票区分 =1 THEN -伝票外税消費税金額 ELSE 伝票外税消費税金額 END 伝票外税消費税金額 FROM S_仕入伝票HF WHERE 伝票区分<>2 AND 支払区分=0
				 UNION ALL SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,0,0,店舗伝票外税消費税金額,伝票外税消費税金額 FROM S_FC仕入調整伝票F) S_仕入伝票HF
                INNER  JOIN  M_店舗  ON  M_店舗.企業CD = S_仕入伝票HF.企業CD  AND  M_店舗.店舗CD  =  S_仕入伝票HF.店舗CD 
                INNER  JOIN  M_企業  ON  M_企業.企業CD = S_仕入伝票HF.企業CD 
                INNER  JOIN  M_企業  AS  M_FCｵｰﾅｰ企業  ON  M_FCｵｰﾅｰ企業.企業CD  =  M_店舗.FCｵｰﾅｰ企業CD 
            WHERE
                S_仕入伝票HF.仕入先CD  =  @numShiireCD  AND  S_仕入伝票HF.精算仕入日  BETWEEN  @varDateF  AND  @varDateT 
            GROUP  BY
                S_仕入伝票HF.企業CD, M_企業.企業略称, M_店舗.FCオーナー企業CD, M_FCオーナー企業.企業略称, S_仕入伝票HF.店舗CD, M_店舗.店舗名称 ) 

    -- 明細ありの場合、伝票単位登録
    ELSE
        INSERT  INTO  WU_請求差額一覧( 
            SESSIONID, 作成日時, 
            企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
            売上日, 出荷日, 伝票番号, 企業伝票番号, 
            FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
            (SELECT
                @varSessionID, @varSysDate,
                S_仕入伝票HF.企業CD, M_企業.企業略称, M_店舗.FCオーナー企業CD, M_FCオーナー企業.企業略称, S_仕入伝票HF.店舗CD, M_店舗.店舗名称, 
                精算仕入日, isNull(仕入日,''), 仕入先伝票番号, 企業伝票番号, 
                店舗伝票合計金額, 伝票合計金額, 店舗伝票外税消費税金額, 伝票外税消費税金額 
            FROM
                (SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,仕入日,
						CASE WHEN 伝票区分 =1 THEN -店舗伝票合計金額 ELSE 店舗伝票合計金額 END 店舗伝票合計金額,
						CASE WHEN 伝票区分 =1 THEN -伝票合計金額 ELSE 伝票合計金額 END 伝票合計金額,
						CASE WHEN 伝票区分 =1 THEN -店舗伝票外税消費税金額 ELSE 店舗伝票外税消費税金額 END 店舗伝票外税消費税金額,
						CASE WHEN 伝票区分 =1 THEN -伝票外税消費税金額 ELSE 伝票外税消費税金額 END 伝票外税消費税金額,
						仕入先伝票番号, 企業伝票番号 FROM S_仕入伝票HF WHERE 伝票区分<>2 AND 支払区分=0
				 UNION ALL SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,'',0,0,店舗伝票外税消費税金額,伝票外税消費税金額,0, 企業伝票番号 FROM S_FC仕入調整伝票F) S_仕入伝票HF
                INNER  JOIN  M_店舗  ON  M_店舗.企業CD = S_仕入伝票HF.企業CD  AND  M_店舗.店舗CD  =  S_仕入伝票HF.店舗CD 
                INNER  JOIN  M_企業  ON  M_企業.企業CD = S_仕入伝票HF.企業CD 
                INNER  JOIN  M_企業  AS  M_FCｵｰﾅｰ企業  ON  M_FCｵｰﾅｰ企業.企業CD  =  M_店舗.FCｵｰﾅｰ企業CD 
            WHERE
                S_仕入伝票HF.仕入先CD  =  @numShiireCD  AND  S_仕入伝票HF.精算仕入日  BETWEEN  @varDateF  AND  @varDateT) 

-- 企業指定の場合
ELSE

    -- 初期化
    SET  @intIdx  =  1
    SET  @intStart  =  1
    
    -- 企業件数分繰り返し
    WHILE  @intIdx  <=  @intKigyoCnt
    BEGIN

        -- 企業CD設定
        SET  @numKigyoCD  =  CONVERT(NUMERIC(8,0), SUBSTRING(@varKigyoData, @intStart, 8))

        -- 明細なしの場合、店舗毎集計登録
        IF  @intMeisaiFlg  =  0
            INSERT  INTO  WU_請求差額一覧( 
                SESSIONID, 作成日時, 
                企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
                売上日, 出荷日, 伝票番号, 企業伝票番号, 
                FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
                (SELECT
                    @varSessionID, @varSysDate,
                    S_仕入伝票HF.企業CD, M_企業.企業略称, M_店舗.FCオーナー企業CD, M_FCオーナー企業.企業略称, S_仕入伝票HF.店舗CD, M_店舗.店舗名称, 
                    '0000/00/00', '0000/00/00', 0, 0,
                    SUM(店舗伝票合計金額), SUM(伝票合計金額), SUM(店舗伝票外税消費税金額), SUM(伝票外税消費税金額) 
                FROM
                (SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,
						CASE WHEN 伝票区分 =1 THEN -店舗伝票合計金額 ELSE 店舗伝票合計金額 END 店舗伝票合計金額,
						CASE WHEN 伝票区分 =1 THEN -伝票合計金額 ELSE 伝票合計金額 END 伝票合計金額,
						CASE WHEN 伝票区分 =1 THEN -店舗伝票外税消費税金額 ELSE 店舗伝票外税消費税金額 END 店舗伝票外税消費税金額,
						CASE WHEN 伝票区分 =1 THEN -伝票外税消費税金額 ELSE 伝票外税消費税金額 END 伝票外税消費税金額
						FROM S_仕入伝票HF WHERE 伝票区分<>2 AND 支払区分=0
				 UNION ALL SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,0,0,店舗伝票外税消費税金額,伝票外税消費税金額 FROM S_FC仕入調整伝票F) S_仕入伝票HF
                    INNER  JOIN  M_店舗  ON  M_店舗.企業CD = S_仕入伝票HF.企業CD  AND  M_店舗.店舗CD  =  S_仕入伝票HF.店舗CD 
                    INNER  JOIN  M_企業  ON  M_企業.企業CD = S_仕入伝票HF.企業CD 
                    INNER  JOIN  M_企業  AS  M_FCｵｰﾅｰ企業  ON  M_FCｵｰﾅｰ企業.企業CD  =  M_店舗.FCｵｰﾅｰ企業CD 
                WHERE
                    S_仕入伝票HF.企業CD  =  @numKigyoCd  AND  S_仕入伝票HF.仕入先CD  =  @numShiireCD  AND  S_仕入伝票HF.精算仕入日  BETWEEN  @varDateF  AND  @varDateT 
                GROUP  BY
                    S_仕入伝票HF.企業CD, M_企業.企業略称, M_店舗.FCオーナー企業CD, M_FCオーナー企業.企業略称, S_仕入伝票HF.店舗CD, M_店舗.店舗名称 ) 

        -- 明細ありの場合、伝票単位登録
        ELSE
            INSERT  INTO  WU_請求差額一覧( 
                SESSIONID, 作成日時, 
                企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
                売上日, 出荷日, 伝票番号, 企業伝票番号, 
                FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
                (SELECT
                    @varSessionID, @varSysDate,
                    S_仕入伝票HF.企業CD, M_企業.企業略称, M_店舗.FCオーナー企業CD, M_FCオーナー企業.企業略称, S_仕入伝票HF.店舗CD, M_店舗.店舗名称, 
                    精算仕入日, isNull(仕入日,''), 仕入先伝票番号, 企業伝票番号, 
                    店舗伝票合計金額, 伝票合計金額, 店舗伝票外税消費税金額, 伝票外税消費税金額 
                FROM
                (SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,仕入日,
						CASE WHEN 伝票区分 =1 THEN -店舗伝票合計金額 ELSE 店舗伝票合計金額 END 店舗伝票合計金額,
						CASE WHEN 伝票区分 =1 THEN -伝票合計金額 ELSE 伝票合計金額 END 伝票合計金額,
						CASE WHEN 伝票区分 =1 THEN -店舗伝票外税消費税金額 ELSE 店舗伝票外税消費税金額 END 店舗伝票外税消費税金額,
						CASE WHEN 伝票区分 =1 THEN -伝票外税消費税金額 ELSE 伝票外税消費税金額 END 伝票外税消費税金額,
						仕入先伝票番号, 企業伝票番号 FROM S_仕入伝票HF WHERE 伝票区分<>2 AND 支払区分=0
				 UNION ALL SELECT 企業CD,店舗CD,仕入先CD,精算仕入日,'',0,0,店舗伝票外税消費税金額,伝票外税消費税金額,0, 企業伝票番号 FROM S_FC仕入調整伝票F) S_仕入伝票HF
                    INNER  JOIN  M_店舗  ON  M_店舗.企業CD = S_仕入伝票HF.企業CD  AND  M_店舗.店舗CD  =  S_仕入伝票HF.店舗CD 
                    INNER  JOIN  M_企業  ON  M_企業.企業CD = S_仕入伝票HF.企業CD 
                    INNER  JOIN  M_企業  AS  M_FCｵｰﾅｰ企業  ON  M_FCｵｰﾅｰ企業.企業CD  =  M_店舗.FCｵｰﾅｰ企業CD 
                WHERE
                    S_仕入伝票HF.企業CD  =  @numKigyoCd  AND  S_仕入伝票HF.仕入先CD  =  @numShiireCD  AND  S_仕入伝票HF.精算仕入日  BETWEEN  @varDateF  AND  @varDateT) 

        -- カウントUP
        SET  @intIdx  =  @intIdx  +  1
        SET  @intStart  =  @intStart  +  8
    END

-- 明細ありの場合、店舗毎集計登録
IF  @intMeisaiFlg  =  1
    INSERT  INTO  WU_請求差額一覧( 
        SESSIONID, 作成日時, 
        企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
        売上日, 出荷日, 伝票番号, 企業伝票番号, 
        FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
        (SELECT
            @varSessionID, @varSysDate,
            企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名, 
            '0000/00/00', '0000/00/00', 0, 0,
            SUM(FC売上金額), SUM(本部売上金額), SUM(FC消費税), SUM(本部消費税) 
        FROM
            WU_請求差額一覧
        WHERE
            SESSIONID  =  @varSessionID  AND  作成日時  =  @varSysDate
        GROUP  BY  企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名 )

-- FCオーナー毎集計登録
INSERT  INTO  WU_請求差額一覧( 
    SESSIONID, 作成日時, 
    企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
    売上日, 出荷日, 伝票番号, 企業伝票番号, 
    FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
    (SELECT
        @varSessionID, @varSysDate,
        企業CD, 企業名, FCオーナーCD, FCオーナー名, 0, null, 
        '0000/00/00', '0000/00/00', 0, 0,
        SUM(FC売上金額), SUM(本部売上金額), SUM(FC消費税), SUM(本部消費税) 
    FROM
        (SELECT 企業CD,企業名,FCオーナーCD,FCオーナー名,FC売上金額,本部売上金額,FC消費税,本部消費税,企業伝票番号 FROM WU_請求差額一覧 
    	 WHERE SESSIONID  =  @varSessionID  AND  作成日時  =  @varSysDate AND 企業伝票番号=0
		 UNION ALL
         SELECT S_FC仕入調整伝票F.企業CD,M_企業.企業略称,S_FC仕入調整伝票F.FCｵｰﾅｰ企業CD,M_FCｵｰﾅｰ企業.企業略称,0,0,店舗伝票外税消費税金額,伝票外税消費税金額,S_FC仕入調整伝票F.企業伝票番号 FROM S_FC仕入調整伝票F
		 INNER  JOIN  M_企業  ON  M_企業.企業CD = S_FC仕入調整伝票F.企業CD 
		 INNER  JOIN  M_企業  AS  M_FCｵｰﾅｰ企業  ON  M_FCｵｰﾅｰ企業.企業CD  =  S_FC仕入調整伝票F.FCｵｰﾅｰ企業CD
		 INNER  JOIN  (SELECT * FROM WU_請求差額一覧  WHERE SESSIONID  =  @varSessionID  AND  作成日時  =  @varSysDate) WK_対象
				  ON S_FC仕入調整伝票F.企業CD=WK_対象.企業CD
				 AND S_FC仕入調整伝票F.FCｵｰﾅｰ企業CD=WK_対象.FCオーナーCD
		 WHERE S_FC仕入調整伝票F.店舗CD=0 
		   AND S_FC仕入調整伝票F.仕入先CD= @numShiireCD
		   AND S_FC仕入調整伝票F.精算仕入日  BETWEEN  @varDateF  AND  @varDateT) WK_伝票 
    GROUP  BY  WK_伝票.企業CD,WK_伝票.企業名,WK_伝票.FCオーナーCD,WK_伝票.FCオーナー名 )

-- 企業毎集計登録
INSERT  INTO  WU_請求差額一覧( 
    SESSIONID, 作成日時, 
    企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
    売上日, 出荷日, 伝票番号, 企業伝票番号, 
    FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
    (SELECT
        @varSessionID, @varSysDate,
        企業CD, 企業名, 0, null, 0, null, 
        '0000/00/00', '0000/00/00', 0, 0,
        SUM(FC売上金額), SUM(本部売上金額), SUM(FC消費税), SUM(本部消費税) 
    FROM
        WU_請求差額一覧
    WHERE
        SESSIONID  =  @varSessionID  AND  作成日時  =  @varSysDate
    AND 店舗CD  =  0  AND  企業伝票番号  =  0
    GROUP  BY  企業CD, 企業名 )

-- 総合計登録
INSERT  INTO  WU_請求差額一覧( 
    SESSIONID, 作成日時, 
    企業CD, 企業名, FCオーナーCD, FCオーナー名, 店舗CD, 店舗名,
    売上日, 出荷日, 伝票番号, 企業伝票番号, 
    FC売上金額, 本部売上金額, FC消費税, 本部消費税 )
    (SELECT
        @varSessionID, @varSysDate,
        999999999, null, 999999999, null, 99999, null, 
        '0000/00/00', '0000/00/00', 0, 0,
        SUM(FC売上金額), SUM(本部売上金額), SUM(FC消費税), SUM(本部消費税) 
    FROM
        WU_請求差額一覧
    WHERE
        SESSIONID  =  @varSessionID  AND  作成日時  =  @varSysDate
    AND FCオーナーCD  =  0  AND  店舗CD  =  0  AND  企業伝票番号  =  0)
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

