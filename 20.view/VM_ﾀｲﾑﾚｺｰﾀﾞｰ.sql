if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_ﾀｲﾑﾚｺｰﾀﾞｰ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_ﾀｲﾑﾚｺｰﾀﾞｰ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [VM_ﾀｲﾑﾚｺｰﾀﾞｰ]
--****** 更新履歴     : Rev 12.8.17 新規作成 by 神田
--****** 更新履歴     : Rev 18.3.13 No.17_001 勤怠大改修PJ（s-682） by 益田
--*************************************************************

CREATE VIEW VM_ﾀｲﾑﾚｺｰﾀﾞｰ

AS

SELECT WK_設定.企業CD
     , WK_設定.店舗CD
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.従業員表示区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.個人認証方式ﾌﾗｸﾞ
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.入店ﾎﾞﾀﾝ名称
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.退店ﾎﾞﾀﾝ名称
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.入店ﾎﾞﾀﾝ表示区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.退店ﾎﾞﾀﾝ表示区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.ｶｳﾝﾄ1表示区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.ｶｳﾝﾄ2表示区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.ｶｳﾝﾄ3表示区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.WEB画面ｻｲｽﾞ区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.利用ﾓｰﾄﾞ区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.部署移動区分
     , M_ﾀｲﾑﾚｺｰﾀﾞｰ.勤怠一覧出力区分
  FROM M_ﾀｲﾑﾚｺｰﾀﾞｰ
 INNER JOIN (
       SELECT M_店舗.企業CD
            , M_店舗.店舗CD
            , CASE WHEN WK_店舗設定.企業CD IS NOT NULL THEN WK_店舗設定.企業CD
                   ELSE CASE WHEN M_企業修正.FC店舗設定 = 1 THEN WK_FC企業設定.企業CD
                             ELSE WK_企業設定.企業CD
                        END
              END AS 設定企業CD
            , CASE WHEN WK_店舗設定.店舗CD IS NOT NULL THEN WK_店舗設定.店舗CD
                   ELSE CASE WHEN M_企業修正.FC店舗設定 = 1 THEN WK_FC企業設定.店舗CD
                             ELSE WK_企業設定.店舗CD
                        END
              END AS 設定店舗CD
      FROM M_店舗
      LEFT JOIN
           M_企業修正
        ON M_店舗.FCｵｰﾅｰ企業CD = M_企業修正.企業CD
     LEFT JOIN
          M_ﾀｲﾑﾚｺｰﾀﾞｰ AS WK_店舗設定
       ON M_店舗.企業CD = WK_店舗設定.企業CD
      AND M_店舗.店舗CD = WK_店舗設定.店舗CD
     LEFT JOIN
          M_ﾀｲﾑﾚｺｰﾀﾞｰ AS WK_企業設定
       ON M_店舗.企業CD = WK_企業設定.企業CD
      AND WK_企業設定.店舗CD = 0
     LEFT JOIN
          M_ﾀｲﾑﾚｺｰﾀﾞｰ AS WK_FC企業設定
       ON M_店舗.FCｵｰﾅｰ企業CD = WK_FC企業設定.企業CD
      AND WK_FC企業設定.店舗CD = 0
      ) AS WK_設定
   ON M_ﾀｲﾑﾚｺｰﾀﾞｰ.企業CD = WK_設定.設定企業CD
  AND M_ﾀｲﾑﾚｺｰﾀﾞｰ.店舗CD = WK_設定.設定店舗CD

 GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

