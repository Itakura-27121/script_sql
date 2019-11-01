--*************************************************************
--****** オブジェクト : ビュー [dbo].[VD_緊急連絡先_取引先_新]
--****** 更新履歴 　　: 2012/05/29 新規作成 Yamamura.
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VD_緊急連絡先_取引先_新') and sysstat & 0xf = 2)
	drop view VD_緊急連絡先_取引先_新
GO

CREATE VIEW VD_緊急連絡先_取引先_新

AS

SELECT M_緊急連絡先_取引先.企業CD
     , M_緊急連絡先_取引先.会社名
     , 0 AS ダミー
     , M_緊急連絡先_取引先.枝 AS 営業所CD
     , IsNull(M_仕入先営業所.営業所名称,'') AS 営業所名
     , M_緊急連絡先_取引先.FAX1
     , M_緊急連絡先_取引先.担当者
     , M_緊急連絡先_取引先.電話番号
     , M_緊急連絡先_取引先.Eﾒｰﾙｱﾄﾞﾚｽ1
     , CASE WHEN WK_ユーザ.企業CD Is Null THEN 1 ELSE 0 END AS 利用停止区分
  FROM M_緊急連絡先_取引先
  LEFT JOIN
       (SELECT DISTINCT
               企業CD
             , 店舗CD
          FROM M_ユーザ
         WHERE 利用者区分 IN (2)
       ) WK_ユーザ
    ON M_緊急連絡先_取引先.企業CD = WK_ユーザ.企業CD
   AND IsNull(M_緊急連絡先_取引先.枝, 0) = WK_ユーザ.店舗CD
  LEFT JOIN M_仕入先営業所
    ON M_緊急連絡先_取引先.企業CD = M_仕入先営業所.仕入先CD
   AND M_緊急連絡先_取引先.枝 = CONVERT(Varchar,M_仕入先営業所.営業所CD)


GO