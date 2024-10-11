SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送変更_仕入先ｶﾚﾝﾀﾞ
GO


CREATE  TRIGGER TR_配送変更_仕入先ｶﾚﾝﾀﾞ
ON     M_仕入先ｶﾚﾝﾀﾞ
FOR INSERT,UPDATE,DELETE
AS
/************************************************************************
 *  オブジェクト: [TR_配送変更_仕入先ｶﾚﾝﾀﾞ]
 *  機能概要    : M_仕入先ｶﾚﾝﾀﾞ変更時にH_配送変更へ更新
 *  備考        : 
 *  更新履歴    : 2010/06/08   新規作成 by 土井
 *              : 2014/05/15   DELETEDのINSERT時にGROUP BYを追加 by 佐藤
 *              : Rev 24.9.2   V2A9-1115_配送確認カレンダーが検索できない件の対応 by 松本
 *              : Rev 24.10.10 V2A9-516 配送締め時間設定の簡素化について（s-1231） by 川村
 ************************************************************************/
    DECLARE @TargetDate  date

    /* DELETEDについて、システム日付の3年前の01/01以降の日付のみ */
    SET @TargetDate = FORMAT(DATEADD(YEAR, -3, GETDATE()), 'yyyy/01/01')

    /**
     * 事前削除：以下を全部削除
     *   企業CD＝０のINSERTEDの仕入先CD
     *   企業CD＞０のINSERTEDの仕入先CD、企業CD
     *   企業CD＝０のDELETEDの仕入先CD
     *   企業CD＞０のDELETEDの仕入先CD、企業CD
     **/
    DELETE FROM H_配送変更F
    WHERE EXISTS
        ( SELECT * FROM INSERTED
          WHERE ( INSERTED.仕入先CD = H_配送変更F.仕入先CD AND INSERTED.企業CD = 0 )
             OR ( INSERTED.仕入先CD = H_配送変更F.仕入先CD AND INSERTED.企業CD = H_配送変更F.企業CD AND INSERTED.企業CD > 0 ) )
       OR EXISTS
        ( SELECT * FROM DELETED
          WHERE DELETED.日付 >= @TargetDate
            AND ( DELETED.仕入先CD = H_配送変更F.仕入先CD AND DELETED.企業CD = 0 )
             OR ( DELETED.仕入先CD = H_配送変更F.仕入先CD AND DELETED.企業CD = H_配送変更F.企業CD AND DELETED.企業CD > 0 ) )

    /**
     * 登録：以下を全部UNIONして登録（※重複はマージする）
     *   企業CD＝０のINSERTEDの仕入先CDと紐づくM_企業仕入先.企業CD
     *   企業CD＞０のINSERTEDの仕入先CD、企業CD
     *   企業CD＝０のDELETEDの仕入先CDと紐づくM_企業仕入先.企業CD
     *   企業CD＞０のDELETEDの仕入先CD、企業CD
     **/
    INSERT INTO H_配送変更F (企業CD, 仕入先CD)
    SELECT M_企業仕入先.企業CD, M_企業仕入先.仕入先CD
      FROM INSERTED
     INNER JOIN M_企業仕入先
        ON M_企業仕入先.仕入先CD = INSERTED.仕入先CD
     WHERE INSERTED.企業CD = 0
     UNION
    SELECT 企業CD, 仕入先CD
      FROM INSERTED
     WHERE 企業CD > 0
     UNION
    SELECT M_企業仕入先.企業CD, M_企業仕入先.仕入先CD
      FROM DELETED
     INNER JOIN M_企業仕入先
        ON M_企業仕入先.仕入先CD = DELETED.仕入先CD
     WHERE DELETED.日付 >= @TargetDate
       AND DELETED.企業CD = 0
     UNION
    SELECT 企業CD, 仕入先CD
      FROM DELETED
     WHERE 日付 >= @TargetDate
       AND 企業CD > 0

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
