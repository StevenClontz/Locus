# Shared Tailwind class lists for form controls and buttons.
module CssClass
  # Dark-mode styling shared by text-like inputs. `dark:scheme-dark` makes native
  # widgets (select menus, date pickers, color pickers) render dark too.
  DARK_INPUT = "dark:scheme-dark dark:bg-white/5 dark:border-locus-rose/40 dark:text-locus-cream dark:placeholder-locus-peach/60 " \
               "dark:focus:border-locus-pink dark:focus:ring-locus-pink dark:disabled:bg-white/10"

  LABEL = "text-sm font-medium text-gray-800 dark:text-locus-cream select-none"
  LABEL_DISABLED = "text-sm font-medium text-gray-500 dark:text-locus-peach/60 select-none"
  SUBLABEL = "text-xs font-normal text-gray-500 dark:text-locus-peach select-none"
  TEXT_FIELD = "mt-1 w-full rounded-md border-gray-200 text-gray-900 shadow-sm sm:text-sm disabled:bg-gray-100 disabled:cursor-not-allowed #{DARK_INPUT}"
  TEXT_FIELD_INLINE = "mt-1 w-full md:mt-0 md:w-auto md:ml-3 md:inline-block rounded-md border-gray-200 text-gray-900 shadow-sm sm:text-sm disabled:bg-gray-100 disabled:cursor-not-allowed #{DARK_INPUT}"
  NUMBER_FIELD = TEXT_FIELD
  NUMBER_FIELD_INLINE = TEXT_FIELD_INLINE
  SELECT = TEXT_FIELD
  SELECT_INLINE = TEXT_FIELD_INLINE
  DATETIME_FIELD = TEXT_FIELD
  DATETIME_FIELD_INLINE = TEXT_FIELD_INLINE
  URL_FIELD = TEXT_FIELD
  EMAIL_FIELD = TEXT_FIELD
  COLOR_FIELD = "inline-block p-1 size-10 bg-white border border-gray-200 cursor-pointer rounded-lg disabled:opacity-50 disabled:pointer-events-none dark:bg-white/5 dark:border-locus-rose/40"
  FILE_UPLOAD = "block w-full text-gray-700 border rounded-lg py-2 px-3 dark:scheme-dark dark:text-locus-cream dark:border-locus-rose/40"
  TEXT_AREA = "mt-2 w-full rounded-lg border-gray-200 align-top shadow-sm sm:text-sm disabled:bg-gray-100 disabled:cursor-not-allowed #{DARK_INPUT}"
  CHECK_BOX = "my-0 ml-1 rounded-md border-gray-400 text-locus-rose shadow-sm sm:text-sm focus:ring-locus-pink disabled:bg-gray-100 disabled:cursor-not-allowed " \
              "dark:bg-white/5 dark:border-locus-rose/60 dark:checked:bg-locus-rose dark:focus:ring-offset-locus-navy"
  SUBMIT = "cursor-pointer inline-block px-4 py-2 text-sm font-medium text-gray-700 hover:bg-gray-50 focus:relative disabled:cursor-not-allowed " \
           "dark:text-locus-cream dark:hover:bg-white/10"
  CANCEL = "cursor-pointer inline-block px-4 py-2 text-sm font-medium text-red-700 hover:bg-red-50 focus:relative disabled:cursor-not-allowed " \
           "dark:text-red-300 dark:hover:bg-red-400/10"
  LINK_BUTTON = "cursor-pointer inline-block px-4 py-2 text-sm font-medium text-gray-500 hover:bg-gray-50 focus:relative disabled:cursor-not-allowed " \
                "dark:text-locus-peach dark:hover:bg-white/10"
  BUTTON_BAR = "inline-flex -space-x-px overflow-hidden rounded-md border border-gray-200 bg-white shadow-sm dark:border-locus-rose/40 dark:bg-white/5"
  LINK = "text-blue-500 underline hover:text-blue-700 hover:no-underline dark:text-locus-blush dark:hover:text-locus-cream"
end
