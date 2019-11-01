if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_‰c‹Æ“ú•ñ_”„ã—\ŽZ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VA_‰c‹Æ“ú•ñ_”„ã—\ŽZ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--**************************************************************
--****** ƒIƒuƒWƒFƒNƒg   : ƒrƒ…[ [VA_‰c‹Æ“ú•ñ_”„ã—\ŽZ]
--****** XV—š—ð       : Rev 15.3.4 V‹Kì¬ by tamura
--**************************************************************

CREATE VIEW [dbo].[VA_‰c‹Æ“ú•ñ_”„ã—\ŽZ]

AS

SELECT
    A_“ú•Ê”„ã—\ŽZF.Šé‹ÆCD
  , A_“ú•Ê”„ã—\ŽZF.“X•ÜCD
  , A_“ú•Ê”„ã—\ŽZF.”„ã“ú
  ,ISNULL(A_“ú•Ê”„ã—\ŽZF.[‹q”],0) AS ‹q”—\ŽZ
  ,ISNULL(A_“ú•Ê”„ã—\ŽZF.[‹àŠz],0) AS —\ŽZ
  ,ISNULL(A_“ú•Ê”„ã—\ŽZF.[’lˆø‹àŠz],0) AS ’lˆø‹àŠz—\ŽZ
      
      
FROM A_“ú•Ê”„ã—\ŽZF


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

