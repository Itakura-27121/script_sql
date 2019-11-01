--*************************************************************
--****** オブジェクト : ビュー [dbo].[VD_緊急連絡先_ﾒｰｶｰ_新]
--****** 更新履歴 　　: 2012/05/29 新規作成 Yamamura.
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VD_緊急連絡先_ﾒｰｶｰ_新') and sysstat & 0xf = 2)
	drop view VD_緊急連絡先_ﾒｰｶｰ_新
GO

CREATE VIEW VD_緊急連絡先_ﾒｰｶｰ_新

AS

SELECT M_緊急連絡先_ﾒｰｶｰ.ASPITﾒｰｶｰCD ﾒｰｶｰCD
     , M_緊急連絡先_ﾒｰｶｰ.ﾒｰｶｰ名称
     , 0 AS ダミー０
     , 0 AS ダミー１
     , '' AS ダミー２
     , M_緊急連絡先_ﾒｰｶｰ.FAX
     , M_緊急連絡先_ﾒｰｶｰ.担当者
     , M_緊急連絡先_ﾒｰｶｰ.電話番号
     , M_緊急連絡先_ﾒｰｶｰ.ﾒｰﾙｱﾄﾞﾚｽ
     , CASE WHEN WK_ユーザ.企業CD Is Null THEN 1 ELSE 0 END AS 利用停止区分
  FROM M_緊急連絡先_ﾒｰｶｰ
  LEFT JOIN
       (SELECT DISTINCT
               企業CD
             , 店舗CD
          FROM M_ユーザ
         WHERE 利用者区分 IN (6)
       ) WK_ユーザ
    ON M_緊急連絡先_ﾒｰｶｰ.ASPITﾒｰｶｰCD = WK_ユーザ.企業CD

GO