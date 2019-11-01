--*************************************************************
--****** オブジェクト : ビュー [dbo].[VD_緊急連絡先_企業]
--****** 更新履歴 　　: 2012/05/29 新規作成 Yamamura.
--*************************************************************
if exists (select * from sysobjects where id = object_id('VD_緊急連絡先_企業_新') and sysstat & 0xf = 2)
	drop view VD_緊急連絡先_企業_新
GO

CREATE VIEW VD_緊急連絡先_企業_新

AS

SELECT M_緊急連絡先_企業.企業CD
     , M_緊急連絡先_企業.企業名
     , M_店舗.店舗区分
     , M_緊急連絡先_企業.店舗CD
     , M_緊急連絡先_企業.店舗名称
     , M_緊急連絡先_企業.FAX
     , M_緊急連絡先_企業.担当者
     , M_緊急連絡先_企業.電話番号
     , M_緊急連絡先_企業.ﾒｰﾙｱﾄﾞﾚｽ
     , CASE WHEN WK_ユーザ.企業CD Is Null THEN 1 ELSE 0 END AS 利用停止区分
  FROM M_緊急連絡先_企業
  LEFT JOIN
       (SELECT DISTINCT
               企業CD
             , 店舗CD
          FROM M_ユーザ
         WHERE 利用者区分 IN (3,4)
       ) WK_ユーザ
    ON M_緊急連絡先_企業.企業CD = WK_ユーザ.企業CD
   AND M_緊急連絡先_企業.店舗CD = WK_ユーザ.店舗CD
  LEFT JOIN	M_店舗 
	ON M_緊急連絡先_企業.企業CD = M_店舗.企業CD
	AND M_緊急連絡先_企業.店舗CD = M_店舗.店舗CD

GO