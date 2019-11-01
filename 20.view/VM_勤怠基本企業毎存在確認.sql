if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_勤怠基本企業毎存在確認]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_勤怠基本企業毎存在確認]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [VM_勤怠基本企業毎存在確認]
--****** 更新履歴     : Rev 18.9.18 新規作成 by 鈴木
--*************************************************************

CREATE VIEW VM_勤怠基本企業毎存在確認

AS

SELECT DISTINCT
       IsNull(FC判定用企業修正.企業CD, M_店舗.企業CD) AS 企業CD
  FROM M_店舗 WITH(NOLOCK)
  LEFT JOIN
       M_企業修正 FC判定用企業修正 WITH(NOLOCK)
    ON M_店舗.FCｵｰﾅｰ企業CD = FC判定用企業修正.企業CD
   AND FC判定用企業修正.FC店舗設定 = 1
 INNER JOIN
       M_勤怠基本 WITH(NOLOCK)
    ON IsNull(FC判定用企業修正.企業CD, M_店舗.企業CD) = M_勤怠基本.企業CD
  INNER JOIN
       M_企業修正 WITH(NOLOCK)
    ON IsNull(FC判定用企業修正.企業CD, M_店舗.企業CD) = M_企業修正.企業CD

GO

SET QUOTED_IDENTIFIER OFF
GO

SET ANSI_NULLS ON
GO
