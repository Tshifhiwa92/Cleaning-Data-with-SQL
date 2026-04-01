/*

Data Cleaning in SQL

*/
Select *
From PortifolioProject..NashvilleHousing
-----------------------------------------------------------------

--Standadise Date Format

Select SaleDate, CONVERT(Date, SaleDate)
From PortifolioProject..NashvilleHousing

 Update NashvilleHousing
 SET SaleDate = CONVERT(Date, SaleDate)

 ALTER TABLE NashvilleHousing
 Add SaleDateConverted Date;

 UPDATE NashvilleHousing
 SET SaleDateConverted = CONVERT(Date, SaleDate)

 ------------------------------------------------------------------
 --Populate Property Address data

 SELECT PropertyAddress
 FROM PortifolioProject..NashvilleHousing
 WHERE PropertyAddress is null

SELECT *
 FROM PortifolioProject..NashvilleHousing
 --WHERE PropertyAddress is null
 ORDER BY ParcelID

 SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress
 , ISNULL(a.PropertyAddress, b.PropertyAddress)
 FROM PortifolioProject..NashvilleHousing a
 JOIN PortifolioProject..NashvilleHousing b
 ON a.ParcelID = b.ParcelID
 AND a.[UniqueID ] <> b.[UniqueID ]
 Where a.PropertyAddress is null


 UPDATE a
 SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
 FROM PortifolioProject..NashvilleHousing a
 JOIN PortifolioProject..NashvilleHousing b
 ON a.ParcelID = b.ParcelID
 AND a.[UniqueID ] <> b.[UniqueID ]
 Where a.PropertyAddress is null

 ------------------------------------------------------------------------

 --Breaking ou address into individual Colums

 SELECT PropertyAddress
 FROM PortifolioProject..NashvilleHousing

 SELECT
 SUBSTRING(PropertyAddress,1,CHARINDEX(',', PropertyAddress) -1) as Address
 ,SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) as Address
 FROM PortifolioProject..NashvilleHousing

 ALTER TABLE NashvilleHousing
 Add PropertySplitAddress NVARCHAR(255);

 UPDATE NashvilleHousing
 SET PropertySplitAddress = SUBSTRING(PropertyAddress,1,CHARINDEX(',', PropertyAddress) -1)

 ALTER TABLE NashvilleHousing
 Add PropertySplitCity NVARCHAR(255);

 UPDATE NashvilleHousing
 SET PropertySplitCity  = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) 

 Select *
From PortifolioProject..NashvilleHousing

------------------------------------------------------------------------------------------------------------------------
--Breaking down the Ownners Address

Select OwnerAddress
From PortifolioProject..NashvilleHousing

Select 
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)
From PortifolioProject..NashvilleHousing

ALTER TABLE NashvilleHousing
 Add OwnerSplitAddress NVARCHAR(255);

 UPDATE NashvilleHousing
 SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)

 ALTER TABLE NashvilleHousing
 Add OwnerSplitCity NVARCHAR(255);

 UPDATE NashvilleHousing
 SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)

 ALTER TABLE NashvilleHousing
 Add OwnerSplitState NVARCHAR(255);

 UPDATE NashvilleHousing
 SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)

 ------------------------------------------------------------------------

 --Change Y and N to Yes and No in "Sold as Vacant" Field

SELECT Distinct(SoldAsVacant), count(SoldAsVacant)
FROM PortifolioProject..NashvilleHousing
GROUP BY SoldAsVacant
ORDER BY 2

SELECT SoldAsVacant,
CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
     WHEN SoldAsVacant = 'N' THEN 'No'
	 ELSE SoldAsVacant
	 END
FROM PortifolioProject..NashvilleHousing

UPDATE NashvilleHousing
SET SoldAsVacant =
CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
     WHEN SoldAsVacant = 'N' THEN 'No'
	 ELSE SoldAsVacant
	 END

	 ------------------------------------------------------------------------------------------------

	 --Remove Duplicates

	 --TO SEARCH
WITH RowNumCTE AS (
SELECT *,
	 ROW_NUMBER() OVER
	 (PARTITION BY ParcelId,
	              PropertyAddress,
				  SalePrice,
				  SaleDate,
				  LegalReference
				  ORDER BY
				  UniqueID) row_num
FROM PortifolioProject..NashvilleHousing
--ORDER BY ParcelID
)
SELECT *    
FROM RowNumCTE
WHERE row_num >1
ORDER BY PropertyAddress

--TO DELETE 
WITH RowNumCTE AS (
SELECT *,
	 ROW_NUMBER() OVER
	 (PARTITION BY ParcelId,
	              PropertyAddress,
				  SalePrice,
				  SaleDate,
				  LegalReference
				  ORDER BY
				  UniqueID) row_num
FROM PortifolioProject..NashvilleHousing
--ORDER BY ParcelID
)
DELETE
FROM RowNumCTE
WHERE row_num >1
ORDER BY PropertyAddress

----------------------------------------------------------------------------------------------

--Delete Unused Column

SELECT *
FROM PortifolioProject..NashvilleHousing

ALTER TABLE PortifolioProject..NashvilleHousing
DROP COLUMN OwnerAddress,PropertyAddress, TaxDistrict

ALTER TABLE PortifolioProject..NashvilleHousing
DROP COLUMN SaleDate