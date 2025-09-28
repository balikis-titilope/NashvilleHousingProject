/*
Cleaning Data in SQL Queries
*/

SELECT * FROM nashvillehousing;

-- Standardize Date Format
SELECT SaleDate, CAST(SaleDate as DATE) FROM nashvillehousing;

ALTER TABLE nashvillehousing
MODIFY COLUMN SaleDate DATE;

-- Populate Property Address data
SELECT * FROM nashvillehousing
-- Where PropertyAddress is null
ORDER BY ParcelID;

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, IFNULL(a.PropertyAddress,b.PropertyAddress)
FROM nashvillehousing a
JOIN nashvillehousing b
	on a.ParcelID = b.ParcelID
	AND a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress IS NULL;

UPDATE a
SET PropertyAddress = IFNULL(a.PropertyAddress,b.PropertyAddress)
FROM nashvillehousing a
JOIN nashvillehousing b
	on a.ParcelID = b.ParcelID
	AND a.UniqueID <> b.UniqueID
Where a.PropertyAddress IS NULL;


-- Breaking out Address into Individual Columns (Address, City, State)
SELECT PropertyAddress FROM nashvillehousing;

SELECT SUBSTRING(PropertyAddress, 1, INSTR(PropertyAddress, ',')-1) as PropertyStreetAddress,
SUBSTRING(PropertyAddress, INSTR(PropertyAddress, ',')+1, LENGTH(PropertyAddress)) as PropertyCity
FROM nashvillehousing;

ALTER TABLE nashvillehousing
ADD COLUMN PropertyStreetAddress VARCHAR(255),
ADD COLUMN PropertyCityAddress VARCHAR(255);

UPDATE nashvillehousing
SET PropertyStreetAddress = SUBSTRING(PropertyAddress, 1, INSTR(PropertyAddress, ',')-1),
    PropertyCityAddress = SUBSTRING(PropertyAddress, INSTR(PropertyAddress, ',')+1, LENGTH(PropertyAddress));

-- SELECT OwnerAddress FROM nashvillehousing;
SELECT SUBSTRING_INDEX(OwnerAddress, ',', 1) , SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1), SUBSTRING_INDEX(OwnerAddress, ',', -1) 
FROM nashvillehousing;

ALTER TABLE nashvillehousing
ADD COLUMN OwnerStreetAddress VARCHAR(255),
ADD COLUMN OwnerCityAddress VARCHAR(255),
ADD COLUMN OwnerStateAddress VARCHAR(255);

UPDATE nashvillehousing
SET OwnerStreetAddress = SUBSTRING_INDEX(OwnerAddress, ',', 1),
	OwnerCityAddress = SUBSTRING_INDEX(SUBSTRING_INDEX(OwnerAddress, ',', 2), ',', -1),
    OwnerStateAddress = SUBSTRING_INDEX(OwnerAddress, ',', -1);
  
SELECT OwnerStreetAddress ,OwnerCityAddress, OwnerStateAddress FROM nashvillehousing;

-- Change Y and N to Yes and No in "Sold as Vacant" field
SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant) FROM nashvillehousing
GROUP BY SoldASVacant
ORDER BY 2;

SELECT SoldAsVacant, 
CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	 WHEN SoldAsVacant = 'N' THEN 'No'
     ELSE SoldAsVacant
     END
FROM nashvillehousing;

UPDATE nashvillehousing
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	 WHEN SoldAsVacant = 'N' THEN 'No'
     ELSE SoldAsVacant
     END;

-- Delete Unused Columns
ALTER TABLE nashvillehousing
DROP COLUMN OwnerAddress, 
DROP COLUMN PropertyAddress,
DROP COLUMN TaxDistrict;
SELECT * FROM nashvillehousing;