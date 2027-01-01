import { PillIcon } from './icons/PharmacyIcons'

interface MedicineArtworkProps {
  form: string
  medicineName: string
  imageUrl?: string
  size?: number
  fill?: boolean
}

/**
 * Displays the medicine product image when provided by the record or pharmacist,
 * or a minimal icon placeholder when no image has been added.
 */
export function MedicineArtwork({
  medicineName,
  imageUrl,
  size = 86,
  fill = false,
}: MedicineArtworkProps) {
  if (!imageUrl) {
    return (
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          color: '#7a9485',
        }}
      >
        <PillIcon size={fill ? 30 : Math.min(28, Math.round(size * 0.4))} />
      </div>
    )
  }

  return (
    <img
      src={imageUrl}
      alt={medicineName}
      loading="lazy"
      style={
        fill
          ? {
              width: '100%',
              height: '100%',
              objectFit: 'contain',
              display: 'block',
            }
          : {
              width: size,
              height: size,
              objectFit: 'contain',
              borderRadius: '10px',
              display: 'block',
            }
      }
    />
  )
}
