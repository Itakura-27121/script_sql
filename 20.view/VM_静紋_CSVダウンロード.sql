if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_静紋_CSVダウンロード]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_静紋_CSVダウンロード]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [VM_静紋_CSVダウンロード]
--****** 更新履歴     : Rev 20.11.4 新規作成 tamura
--*************************************************************

CREATE VIEW VM_静紋_CSVダウンロード

AS

SELECT [企業CD]
      ,[社員CD]
      ,[KeyCD]
  FROM [M_静紋] WITH (NOLOCK) 

 GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO